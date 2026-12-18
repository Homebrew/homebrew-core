class NodeSass < Formula
  desc "JavaScript implementation of a Sass compiler"
  homepage "https://github.com/sass/dart-sass"
  url "https://registry.npmjs.org/sass/-/sass-2.1.0.tgz"
  sha256 "362a18a1c8587bb5c8f477a88ca2412ad00cd674f2f54a0860428b8de125e59d"
  license "MIT"

  bottle do
    manifest_sha256 "27bfd64b25ef0cf9776363d1fa14fdf9eae29be41dea8d616c7e3e7ebb357aba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1f3a906af6a78a57ad6a0d499a811520ee8c8e17343121b31760e93804c27f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1f3a906af6a78a57ad6a0d499a811520ee8c8e17343121b31760e93804c27f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1f3a906af6a78a57ad6a0d499a811520ee8c8e17343121b31760e93804c27f0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6a5f0ec9752995587acb7b297c88767abb844afd73f1169c40dab99c3893433"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "768bdc76e9ee6259aba2bb3c6148d0cb62b0d0392168e689e4b77e86c83a732e"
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
