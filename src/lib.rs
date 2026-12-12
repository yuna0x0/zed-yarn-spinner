use std::fs;

use zed_extension_api::{
    self as zed, LanguageServerId, LanguageServerInstallationStatus, Result,
    serde_json::Value,
    settings::{CommandSettings, LspSettings},
};

/// The key of the language server in `extension.toml` and in the `lsp` settings.
const SERVER_ID: &str = "yarn-spinner-lsp";
/// The repository whose releases hold the language server builds.
const SERVER_REPOSITORY: &str = "yuna0x0/YarnSpinner-LSP";
/// Each release is unpacked into a directory with this prefix and its tag.
const SERVER_DIR_PREFIX: &str = "yarn-spinner-lsp-";

struct YarnSpinnerExtension {
    cached_binary_path: Option<String>,
}

fn is_file(path: &str) -> bool {
    fs::metadata(path).is_ok_and(|stat| stat.is_file())
}

fn binary_name(platform: zed::Os) -> &'static str {
    match platform {
        zed::Os::Windows => "YarnLanguageServer.exe",
        zed::Os::Mac | zed::Os::Linux => "YarnLanguageServer",
    }
}

/// The name of the release asset for a platform, or `None` if no build exists
/// for it.
fn asset_name(platform: zed::Os, arch: zed::Architecture) -> Option<String> {
    let os = match platform {
        zed::Os::Mac => "osx",
        zed::Os::Linux => "linux",
        zed::Os::Windows => "win",
    };
    let arch = match arch {
        zed::Architecture::Aarch64 => "arm64",
        zed::Architecture::X8664 => "x64",
        zed::Architecture::X86 => return None,
    };
    Some(format!("yarnspinner.languageserver-{os}-{arch}.zip"))
}

/// A server left in the working directory by an earlier download.
fn installed_binary(binary_name: &str) -> Option<String> {
    fs::read_dir(".")
        .ok()?
        .flatten()
        .filter_map(|entry| entry.file_name().into_string().ok())
        .filter(|name| name.starts_with(SERVER_DIR_PREFIX))
        .map(|name| format!("{name}/{binary_name}"))
        .find(|path| is_file(path))
}

/// Removes everything in the working directory except `keep`.
fn remove_other_versions(keep: &str) {
    let Ok(entries) = fs::read_dir(".") else {
        return;
    };
    for entry in entries.flatten() {
        if entry.file_name().to_str() == Some(keep) {
            continue;
        }
        let path = entry.path();
        if path.is_dir() {
            fs::remove_dir_all(path).ok();
        } else {
            fs::remove_file(path).ok();
        }
    }
}

impl YarnSpinnerExtension {
    /// Returns the path of the downloaded server. The latest release is
    /// downloaded first if it is not there yet. If that fails, for example
    /// without a connection, a server from an earlier download is used.
    fn downloaded_binary(&mut self, language_server_id: &LanguageServerId) -> Result<String> {
        if let Some(path) = &self.cached_binary_path
            && is_file(path)
        {
            return Ok(path.clone());
        }

        let (platform, arch) = zed::current_platform();
        let binary_name = binary_name(platform);
        let asset_name = asset_name(platform, arch).ok_or_else(|| {
            "no Yarn Spinner language server build exists for this architecture".to_string()
        })?;

        let path = latest_binary(language_server_id, binary_name, &asset_name)
            .or_else(|error| installed_binary(binary_name).ok_or(error))?;
        self.cached_binary_path = Some(path.clone());
        Ok(path)
    }
}

/// Downloads the latest release unless it is already in the working directory,
/// and returns the path of its server.
fn latest_binary(
    language_server_id: &LanguageServerId,
    binary_name: &str,
    asset_name: &str,
) -> Result<String> {
    zed::set_language_server_installation_status(
        language_server_id,
        &LanguageServerInstallationStatus::CheckingForUpdate,
    );
    let release = zed::latest_github_release(
        SERVER_REPOSITORY,
        zed::GithubReleaseOptions {
            require_assets: true,
            pre_release: false,
        },
    )?;

    let version_dir = format!("{SERVER_DIR_PREFIX}{}", release.version);
    let binary_path = format!("{version_dir}/{binary_name}");
    if is_file(&binary_path) {
        return Ok(binary_path);
    }

    let asset = release
        .assets
        .iter()
        .find(|asset| asset.name == asset_name)
        .ok_or_else(|| {
            format!(
                "release {} of {SERVER_REPOSITORY} has no asset {asset_name}",
                release.version
            )
        })?;

    zed::set_language_server_installation_status(
        language_server_id,
        &LanguageServerInstallationStatus::Downloading,
    );
    zed::download_file(
        &asset.download_url,
        &version_dir,
        zed::DownloadedFileType::Zip,
    )
    .map_err(|error| format!("failed to download {asset_name}: {error}"))?;
    zed::make_file_executable(&binary_path)?;

    remove_other_versions(&version_dir);
    Ok(binary_path)
}

impl zed::Extension for YarnSpinnerExtension {
    fn new() -> Self {
        Self {
            cached_binary_path: None,
        }
    }

    fn language_server_command(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<zed::Command> {
        let binary = LspSettings::for_worktree(SERVER_ID, worktree)
            .ok()
            .and_then(|settings| settings.binary);
        let (path, args, env) = match binary {
            Some(CommandSettings {
                path,
                arguments,
                env,
            }) => (
                path,
                arguments.unwrap_or_default(),
                env.unwrap_or_default().into_iter().collect(),
            ),
            None => (None, Vec::new(), Vec::new()),
        };

        // A server set in the settings or found on the PATH is used as it is.
        // Otherwise the server comes from a release of SERVER_REPOSITORY.
        let command = if let Some(path) = path {
            path
        } else if let Some(path) = worktree.which("YarnLanguageServer") {
            path
        } else {
            self.downloaded_binary(language_server_id)
                .inspect_err(|error| {
                    zed::set_language_server_installation_status(
                        language_server_id,
                        &LanguageServerInstallationStatus::Failed(error.clone()),
                    );
                })?
        };

        Ok(zed::Command { command, args, env })
    }

    fn language_server_initialization_options(
        &mut self,
        _language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<Option<Value>> {
        Ok(LspSettings::for_worktree(SERVER_ID, worktree)
            .ok()
            .and_then(|settings| settings.initialization_options))
    }

    fn language_server_workspace_configuration(
        &mut self,
        _language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<Option<Value>> {
        Ok(LspSettings::for_worktree(SERVER_ID, worktree)
            .ok()
            .and_then(|settings| settings.settings))
    }
}

zed::register_extension!(YarnSpinnerExtension);
