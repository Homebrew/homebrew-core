class Docmd < Formula
  desc "Minimal Markdown documentation generator"
  homepage "https://docmd.io"
  url "https://registry.npmjs.org/@docmd/core/-/core-0.11.2.tgz"
  sha256 "0beb04a711d9023cfff543375860ed6770cfd3938d4eb9ae492397c9c4452285"
  license "MIT"

  bottle do
    manifest_sha256 "90aca2f51b695e3bc9786a6b93c70480aaf6e6495d412a5d4945c6bff131fef5"
    sha256 cellar: :any,                 arm64_golden_gate: "6b3229bbd8aea9cef1ce7782b6679d1dac369781f79e2bb59685ef859793276a"
    sha256 cellar: :any,                 arm64_tahoe:       "6b3229bbd8aea9cef1ce7782b6679d1dac369781f79e2bb59685ef859793276a"
    sha256 cellar: :any,                 arm64_sequoia:     "6b3229bbd8aea9cef1ce7782b6679d1dac369781f79e2bb59685ef859793276a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "18aa8eaeadfe8f13777e0a1679e8cefaf38e12575176521f0c5d341ef228a307"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "38870ef281277911123dd3d7305efefedda97ea6190fa377a1df6c5c58c44f6b"
  end

  depends_on "esbuild" # for prebuilt binaries
  depends_on "node"

  on_linux do
    depends_on "xsel"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove pre-built binaries
    rm_r(libexec/"lib/node_modules/@docmd/core/node_modules/@esbuild")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/docmd --version")

    system bin/"docmd", "init"
    assert_path_exists testpath/"docmd.config.json"
    assert_match 'title: "Quick Start"', (testpath/"docs/index.md").read
  end
end
