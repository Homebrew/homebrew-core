class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://geminicli.com"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.73.0.tgz"
  sha256 "e0353318f007d18db3f66033f24d918e0b106ee1b19b904388117cfab06194d0"
  license "Apache-2.0"

  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "ae5e3702e88b253b308bc8763a6c37ab26bb91c0146b8df0c2c98b060d6bc585"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c44cf27a6b7eece074fea7c816097eea4aa27df67387bc22d5db1b5b303aa8d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7fa325eef174bfd5a34da76a4737a7e5784ad5cbde29010873f7321a6ea7b379"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bfef3311fceb40246c8fc78c56092573c130ea1b5c7f0e7a92d78cce03b17a50"
    sha256 cellar: :any,                 arm64_linux:       "d6e9eec9c84c295303d6e1a5d612b8c895765059c8ad3135e2491e20ffb27757"
    sha256 cellar: :any,                 x86_64_linux:      "03ea8bb4adf9bb82eb705304ab71374e36d42c8c7188f78a452603e78b154fb4"
  end

  deprecate! date: "2026-06-18", because: :unsupported, replacement_cask: "antigravity-cli"
  disable! date: "2026-12-18", because: :unsupported, replacement_cask: "antigravity-cli"

  depends_on "node"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "glib"
    depends_on "libsecret"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@google/gemini-cli/node_modules"
    cd node_modules/"@github/keytar" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gemini --version")

    assert_match "Please set an Auth method", shell_output("#{bin}/gemini --prompt Homebrew 2>&1", 41)
  end
end
