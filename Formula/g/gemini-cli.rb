class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://geminicli.com"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.72.0.tgz"
  sha256 "ab9914c5947dd013afa8d8d9177d2950f3149a0ba7a211dcb2ea79ee97f3a236"
  license "Apache-2.0"

  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "cff36ee95b99449287c64b05d2f3bac660d8933b9801e924d5d3a83801b6a0ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e7b2eb3a303f4fb4618bd43ddb47bf64e5ca3920b6163110ecae6ce1b9177183"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c65cd061ccb7dccea806d275ce2a5a53404489abe1627b5138dd7d0592fba52d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f71abe08207eaf22607165e5c1ad52d47900a5dee64ad29b5aff06545e3cc714"
    sha256 cellar: :any,                 arm64_linux:       "d4f99d57097e67d767878e237d44482ac84a271e0a27fb5a5f641e80babf5140"
    sha256 cellar: :any,                 x86_64_linux:      "8e6505bb02fa051f7fa833fc13767e8af026344da5111d122b30c24f2479de68"
  end

  deprecate! date: "2026-06-18", because: :unsupported, replacement_cask: "antigravity-cli"
  disable! date: "2026-12-18", because: :unsupported, replacement_cask: "antigravity-cli"

  depends_on "node"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "glib"
    depends_on "libsecret"
  end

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
