class NodeSass < Formula
  desc "JavaScript implementation of a Sass compiler"
  homepage "https://github.com/sass/dart-sass"
  url "https://registry.npmjs.org/sass/-/sass-2.2.0.tgz"
  sha256 "22e13c700cf58e379fb38a66300aa7232d12c8daaa557b14d13d10f67ae8eafd"
  license "MIT"

  bottle do
    manifest_sha256 "078a29949a1ad76452e8fb99cddd1766f52aa48e2468b8af6028d55e5b7be32c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9736a40380b99d79e141a938d4b3c710c1d2c7aee1a7eb8de6d5127f1a7857ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9736a40380b99d79e141a938d4b3c710c1d2c7aee1a7eb8de6d5127f1a7857ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9736a40380b99d79e141a938d4b3c710c1d2c7aee1a7eb8de6d5127f1a7857ba"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4db1893a78896841558a58cf63db7a9ec1e92e2a61cb77cfed7e065173fa1e9c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b0662ba0c07f773d6aa333deb06d4ec9b8bfb851be7b0549dd4401d46f0b0e20"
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
