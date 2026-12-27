class GeminiCli < Formula
  desc "Interact with Google Gemini AI models from the command-line"
  homepage "https://geminicli.com"
  url "https://registry.npmjs.org/@google/gemini-cli/-/gemini-cli-0.74.0.tgz"
  sha256 "2ac927d29fbd2bcf8f9f0b8b565ef7a447ba573bdba88f21bc0f0d9e24d30b9e"
  license "Apache-2.0"

  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "8d90cbaedc2ccdb6ab7b657345c83813a722613b42ee2b331b25331601138dd4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0badb4c6158a8b7c2613174777596186000ceab7830bc9f23d2ed827b54ec202"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05225e67f46d1602c0153605c628487ec30ae092eaaa482814e1951a0295cfc5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18db9993ee30d1821c750f3b3c8720ed279ab47c194a74eb532bc1b4ab6a3c33"
    sha256 cellar: :any,                 arm64_linux:       "fd8e5fdf1b49b2003a63dff1476b7fa59258b50d72cc40770175e8fabd2c7b46"
    sha256 cellar: :any,                 x86_64_linux:      "9a237d31683a54f5efd17e382d4b644b7d59c9709a6630fcdab314be61de5877"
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
