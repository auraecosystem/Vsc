//! Rust interface to the repository-local `.vsc/build/build.sh` tool.
//!
//! This module does not implement a compiler. It provides a typed interface for
//! invoking the existing repository build entry point and returning its output.
//! The repository must have a Cargo manifest before this module can be compiled
//! as part of a Rust crate.

use std::io;
use std::path::PathBuf;
use std::process::{Command, Output};

/// Supported modes of the repository-local build script.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum BuildMode {
    /// Detect a supported project manifest and build it.
    Auto,
    /// Report installed toolchains without building the application.
    Check,
    /// Build the first discovered .NET solution or project.
    Dotnet,
    /// Build the discovered Rust crate.
    Rust,
    /// Install root Node.js dependencies and run the package build script.
    Node,
    /// Install root Node.js dependencies and run the package test script.
    NodeTest,
}

impl BuildMode {
    /// Return the command-line argument understood by `.vsc/build/build.sh`.
    pub const fn as_argument(self) -> &'static str {
        match self {
            Self::Auto => "--auto",
            Self::Check => "--check",
            Self::Dotnet => "--dotnet",
            Self::Rust => "--rust",
            Self::Node => "--node",
            Self::NodeTest => "--node-test",
        }
    }
}

/// Errors returned while starting or executing the build script.
#[derive(Debug)]
pub enum BuildError {
    /// The build script could not be started.
    Io(io::Error),
    /// The build script ran but returned a non-zero exit status.
    Failed {
        /// Process exit code, when the operating system supplied one.
        status: Option<i32>,
        /// Standard error emitted by the build script.
        stderr: String,
    },
}

impl std::fmt::Display for BuildError {
    fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Self::Io(error) => write!(formatter, "could not start Vsc build script: {error}"),
            Self::Failed { status, stderr } => {
                write!(formatter, "Vsc build script failed (status {status:?})")?;
                if !stderr.is_empty() {
                    write!(formatter, ": {stderr}")?;
                }
                Ok(())
            }
        }
    }
}

impl std::error::Error for BuildError {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        match self {
            Self::Io(error) => Some(error),
            Self::Failed { .. } => None,
        }
    }
}

/// Run the repository-local build script in the crate's manifest directory.
///
/// The returned `Output` contains captured stdout and stderr. A non-zero
/// process exit is converted to `BuildError::Failed`.
pub fn run(mode: BuildMode) -> Result<Output, BuildError> {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let script = root.join(".vsc").join("build").join("build.sh");

    let output = Command::new("bash")
        .arg(script)
        .arg(mode.as_argument())
        .current_dir(root)
        .output()
        .map_err(BuildError::Io)?;

    if output.status.success() {
        Ok(output)
    } else {
        Err(BuildError::Failed {
            status: output.status.code(),
            stderr: String::from_utf8_lossy(&output.stderr).into_owned(),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::BuildMode;

    #[test]
    fn build_modes_map_to_script_arguments() {
        assert_eq!(BuildMode::Auto.as_argument(), "--auto");
        assert_eq!(BuildMode::Check.as_argument(), "--check");
        assert_eq!(BuildMode::Dotnet.as_argument(), "--dotnet");
        assert_eq!(BuildMode::Rust.as_argument(), "--rust");
        assert_eq!(BuildMode::Node.as_argument(), "--node");
        assert_eq!(BuildMode::NodeTest.as_argument(), "--node-test");
    }
}
