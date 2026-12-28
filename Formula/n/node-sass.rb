class NodeSass < Formula
  desc "JavaScript implementation of a Sass compiler"
  homepage "https://github.com/sass/dart-sass"
  url "https://registry.npmjs.org/sass/-/sass-2.3.0.tgz"
  sha256 "900582d0dad6b9c2e0fa748613020cb116d049ea62ff609c3b2d4699432147e9"
  license "MIT"

  bottle do
    manifest_sha256 "1d5571b46faf6e0d58bee156a9ae6743824d80288ec394cf670fd3f95b3527c2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "20b5ad57d86fdfe7cf7faba602ffd721012fd55ebfb960da31d274bf29cb3eb2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "20b5ad57d86fdfe7cf7faba602ffd721012fd55ebfb960da31d274bf29cb3eb2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "20b5ad57d86fdfe7cf7faba602ffd721012fd55ebfb960da31d274bf29cb3eb2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e36f2ec9b55f2523d4e149ccc245e6562ca48a6e8b39eb7ac73bf26f703c4f20"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4c92fc5061354a1437dca195c1ed72cc285b73a3ddb97e9109c95fa0371f071b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"test.scss").write <<~SCSS
      div {
        img {
          border: 0px;
        }
      }
    SCSS

    assert_equal "div img{border:0px}",
    shell_output("#{bin}/sass --style=compressed test.scss").strip
  end
end
