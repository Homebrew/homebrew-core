class CodeCli < Formula
  desc "Command-line interface built-in Visual Studio Code"
  homepage "https://code.visualstudio.com"
  url "https://github.com/microsoft/vscode/archive/refs/tags/1.150.0.tar.gz"
  sha256 "37db3a563d4bf30d756377cdd7cc0ca89afa459bacddbd97093344e157ee9159"
  license "MIT"
  head "https://github.com/microsoft/vscode.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f631cc8bfd8273ed24ec31d7de7502a1016d0e318054571aacc2365cf607060a"
    sha256 cellar: :any, arm64_golden_gate: "1f597f4859f4030b9ba84f46cb131d138968a15aa40a0053a10ca8fd6a5a021f"
    sha256 cellar: :any, arm64_tahoe:       "63b86c286237babe27b1ecb38ecbde57b7070110682e72f37828779ca904bfb0"
    sha256 cellar: :any, arm64_sequoia:     "1f9b1c68749d273fc23542f6837170ad6cb93de97e9e17db21868ca100231f50"
    sha256 cellar: :any, arm64_linux:       "1278d0ded5183b75eaeff8d72814c95155d0956772482163b141a79d17ebe63b"
    sha256 cellar: :any, x86_64_linux:      "ee9f4b565347a6efd072370412daa3b73342d7d7ecf79f94d6b885905020deb9"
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
