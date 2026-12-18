class NodeSass < Formula
  desc "JavaScript implementation of a Sass compiler"
  homepage "https://github.com/sass/dart-sass"
  url "https://registry.npmjs.org/sass/-/sass-2.1.0.tgz"
  sha256 "362a18a1c8587bb5c8f477a88ca2412ad00cd674f2f54a0860428b8de125e59d"
  license "MIT"

  bottle do
    manifest_sha256 "68061b6745144776fa693f21e3e26da8990f8882e9090e5be8f3912c41ff04f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "010720405ef60ccfdb38f9941209e1c29d1e76ed39978e700fce6566a5e94c66"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "010720405ef60ccfdb38f9941209e1c29d1e76ed39978e700fce6566a5e94c66"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "010720405ef60ccfdb38f9941209e1c29d1e76ed39978e700fce6566a5e94c66"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2c14bdf34115ffadf52d76214a031e2511f4e2ec5ad8da901f7b55aa86a2b94c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7c27ba3edacfa78257d73676fdc1a03dc6bd11d06d6ac099ab719ad008de28c1"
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
