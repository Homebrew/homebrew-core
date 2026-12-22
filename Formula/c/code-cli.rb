class CodeCli < Formula
  desc "Command-line interface built-in Visual Studio Code"
  homepage "https://code.visualstudio.com"
  url "https://github.com/microsoft/vscode/archive/refs/tags/1.151.1.tar.gz"
  sha256 "065cb1bae23dc8e36a2d3fa00470ed065956768801f1edb816d2ce00c971e33f"
  license "MIT"
  head "https://github.com/microsoft/vscode.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e15b7d7149ec9c3c0de70e173760229c6260e737f0eabf3ace4aab06097ed913"
    sha256 cellar: :any, arm64_golden_gate: "b3947cdc3e7540e8568bfce43afa34a147132060412fde4cc9e0b4b783944a5e"
    sha256 cellar: :any, arm64_tahoe:       "3609a6589ae502b0ea8cccf6670e5fe84295043cd3c7db3f7c761708f1393ee1"
    sha256 cellar: :any, arm64_sequoia:     "fedc8a4708a613c966ca17d9e589fcc441aeef5850b45b25ff30b9ca28fc5ff5"
    sha256 cellar: :any, arm64_linux:       "152bd097fbf244584daba568991a008de3e676d2d7e5d5968954e45742030e24"
    sha256 cellar: :any, x86_64_linux:      "8a0bc17005e253f21bf0fcad781f791c1783b2fbbd2ad3110ee7690da40fb3a1"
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
