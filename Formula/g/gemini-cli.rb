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
    manifest_sha256 "7a69cf6d09c092bb6e678164e785653d2242d56d5b1ec7fd97f61c1b20663a1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be465cbb2f0ef07e6e7059f0bc20a4a4ac3ca78768d05895482d4469ac6d789a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04cec480146b6fdedd7ad5d519bb49be7732086659b8e661e0121ab73642c4bd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a9287b45915eb226002c26b2f193183506fda74c432e447b38e443e2b2a75847"
    sha256 cellar: :any,                 arm64_linux:       "99ee501411dad8fb0f2cfe2768cdf8e9b250cd0e4741937f091052a8b758a603"
    sha256 cellar: :any,                 x86_64_linux:      "f65c7afadcaaa5ba734d6f06edc14c9df65c50fbf0ca1844ada301f9b8e0636b"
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
