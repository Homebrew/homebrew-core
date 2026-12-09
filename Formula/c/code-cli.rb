class CodeCli < Formula
  desc "Command-line interface built-in Visual Studio Code"
  homepage "https://code.visualstudio.com"
  url "https://github.com/microsoft/vscode/archive/refs/tags/1.149.1.tar.gz"
  sha256 "a56a30a3ca6927a2bb8153f921e6bafccff556281e36ebeee22e34e34282c1db"
  license "MIT"
  head "https://github.com/microsoft/vscode.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "761143f1bfa12f2d1a1217a78a066744fbce2cf8202861e645f34ff6c54aba2f"
    sha256 cellar: :any, arm64_golden_gate: "a4310cd1f956bebaad81eb6bd7e50f806a1024985b0b16bc9f2ec3c3005d3052"
    sha256 cellar: :any, arm64_tahoe:       "d4ae890e16bfaed69be9cec530cd6da2dd632a24cdd3284551ac53468c65c4b9"
    sha256 cellar: :any, arm64_sequoia:     "f17c68ccfd3c9f05f47cd73bebdcc06fc94d10b87acd48f4f8e57ed8f9c9e4b0"
    sha256 cellar: :any, arm64_linux:       "e4a72f3ddf13df9aaa139c03285d86073cdb96538e2931f19f963068d762cf8f"
    sha256 cellar: :any, x86_64_linux:      "97a901a49ca9233d46924f6ebcb4be460c1133c2664a35cd86eda5a62d6d07e9"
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
