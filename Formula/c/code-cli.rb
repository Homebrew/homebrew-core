class CodeCli < Formula
  desc "Command-line interface built-in Visual Studio Code"
  homepage "https://code.visualstudio.com"
  url "https://github.com/microsoft/vscode/archive/refs/tags/1.151.0.tar.gz"
  sha256 "18e6f578b9aa6f225dd84fdba87ce6b021ce439226c3d7c7fb4de4a5a2f866ba"
  license "MIT"
  head "https://github.com/microsoft/vscode.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ece2143650c9efec415f9833f4d125efa3e88a2dae1fd12289b0369997580a12"
    sha256 cellar: :any, arm64_golden_gate: "9121613a6743b0e5eb9fc295bb8aa3c414ea023c5a3c928046c2e33d4603fcf7"
    sha256 cellar: :any, arm64_tahoe:       "7725a1f97137e1449f77078bd5ab3fb45dfadc71fd601602aca697f3e4b5fb2c"
    sha256 cellar: :any, arm64_sequoia:     "8844465f761c4323d32891f51ee2e35fbe418aa81df153e9304125c948eb305a"
    sha256 cellar: :any, arm64_linux:       "ea81f5fe19499ecf0a31d8c42b6bed1bf0a492487ee32926dba03371dee4469a"
    sha256 cellar: :any, x86_64_linux:      "01d3c847956f09bdb6f14d45d64d24cf7d3b3d15a0930a19b1342cb0e967424b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    cd "cli" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    # https://crates.io/crates/openssl#manual-configuration
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    ENV["VSCODE_CLI_NAME_LONG"] = "Code OSS"

    cd "cli" do
      system "cargo", "install", *std_cargo_args
    end
  end

  test do
    require "utils/linkage"

    assert_match "Successfully removed all unused servers",
      shell_output("#{bin}/code tunnel prune")
    assert_match version.to_s, shell_output("#{bin}/code --version")

    linked_libraries = [
      dep("openssl").opt_lib/shared_library("libssl"),
      dep("openssl").opt_lib/shared_library("libcrypto"),
    ]

    linked_libraries.each do |library|
      assert Utils.binary_linked_to_library?(bin/"code", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
