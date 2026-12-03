class CodeCli < Formula
  desc "Command-line interface built-in Visual Studio Code"
  homepage "https://code.visualstudio.com"
  url "https://github.com/microsoft/vscode/archive/refs/tags/1.149.0.tar.gz"
  sha256 "68688ec02f219a7be9e1ba6fc89d1f5892f8cc04df5be716aec6d0116dbf4e02"
  license "MIT"
  head "https://github.com/microsoft/vscode.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2b122af2aee629498c3d571b73d30f953bd608b7cfecad83b12ecddbb8f28439"
    sha256 cellar: :any, arm64_golden_gate: "c84a867ab3f09d3e464018a9b56f99b3fd9a8919a5319558bb0bbdf90987fc1c"
    sha256 cellar: :any, arm64_tahoe:       "43296484d3554b955a1ae5b9267d1aab8b4629db4e07541b313af81b32010850"
    sha256 cellar: :any, arm64_sequoia:     "edd8ec005082e7635c95a0be0f76e44d80d7977ab6db5f595f0df0384f0898a7"
    sha256 cellar: :any, arm64_linux:       "3d68a6b8f297b8178132e7f438b2b83cd01d0232ef3ba58dcf2428d6e450ec00"
    sha256 cellar: :any, x86_64_linux:      "61fb70cda43ae96890ed00eb715170dd8da7a1c2c6ffb9abcb341f175b490794"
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
