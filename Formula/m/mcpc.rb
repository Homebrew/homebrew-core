class Mcpc < Formula
  desc "Universal command-line client for the Model Context Protocol (MCP)"
  homepage "https://github.com/apify/mcpc"
  url "https://registry.npmjs.org/@apify/mcpc/-/mcpc-0.9.0.tgz"
  sha256 "928c2d70715574e86ee9dba93bbf6719e4930263665e3623ff9ea01d650daacc"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "2140855ad9b3f3d485d99b5b9c5d4357e402b4e06beceac9bba742970081b469"
    sha256 cellar: :any,                 arm64_golden_gate: "99fd2ae5ceedf1accd09254bc27ee4429ac5cf7cf16b93336337e6e47586f4b4"
    sha256 cellar: :any,                 arm64_tahoe:       "89c323f87aaeeaffba220dab064f1410d85a04daba73b77eb708eeca8ff8dbe1"
    sha256 cellar: :any,                 arm64_sequoia:     "e3034fe63f6ce7f19d8019767f5a5990feb71b4b736973a881b9f715fc306c5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38d2bdefa5e41dc617a99901e70918b37c4a638480965e930dd61286793203f0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b2b33f1835ebdee904ea8199f1fe76ba264ca12e5e50ec75de603bbe11b424fb"
  end

  depends_on "node"

  on_macos do
    depends_on "rust" => :build
  end

  resource "keyring" do
    url "https://github.com/Brooooooklyn/keyring-node/archive/refs/tags/v2.1.3.tar.gz"
    sha256 "e5e626dacf2a3d5474258e12a90d642631b8aa768c691def81384efd3293aca8"

    livecheck do
      url "https://raw.githubusercontent.com/apify/mcpc/v#{LATEST_VERSION}/pnpm-lock.yaml"
      regex(/^v?(\d+(?:\.\d+)+)$/i)
      strategy :yaml do |yaml, regex|
        yaml.dig("importers", ".", "dependencies", "@napi-rs/keyring", "version")&.[](regex, 1)
      end
    end
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec/"bin/mcpc"

    return unless OS.mac?

    node_modules = libexec/"lib/node_modules/@apify/mcpc/node_modules"
    resource("keyring").stage do
      system "cargo", "build", "--lib", "--release"
      dylib = Pathname.pwd/"target/release/libnapi_keyring.dylib"
      node_modules.glob("@napi-rs/keyring-darwin-*/*.node").each { |prebuilt| cp dylib, prebuilt }
    end
  end

  test do
    ENV["MCPC_HOME_DIR"] = testpath/".mcpc"

    assert_match version.to_s, shell_output("#{bin}/mcpc --version")

    listing = JSON.parse(shell_output("#{bin}/mcpc --json"))
    assert_empty listing["sessions"]
    assert_empty listing["profiles"]

    assert_match "Session not found: @nope", shell_output("#{bin}/mcpc @nope tools-list 2>&1", 1)

    # mcpc silently falls back to file-based credential storage when the
    # OS keychain addon fails to load, so check that it loads.
    keyring = libexec/"lib/node_modules/@apify/mcpc/node_modules/@napi-rs/keyring"
    system formula_opt_bin("node")/"node", "-e", "require('#{keyring}')"
  end
end
