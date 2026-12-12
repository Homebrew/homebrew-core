class NodeSass < Formula
  desc "JavaScript implementation of a Sass compiler"
  homepage "https://github.com/sass/dart-sass"
  url "https://registry.npmjs.org/sass/-/sass-1.109.0.tgz"
  sha256 "94895b7e0bad64c9b2ec51e71a65d1ef2a482a45a895ad4675bbfadfc08a3862"
  license "MIT"

  bottle do
    manifest_sha256 "215401a37e56a67a11a9b5bf63f70d7b72aacbddd41fdf2be3fedae9dbb36571"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0438312eafcc10ad5ca94f7fac0deb68bcd2982f1bfaf2441150e8635b5d3e08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0438312eafcc10ad5ca94f7fac0deb68bcd2982f1bfaf2441150e8635b5d3e08"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0438312eafcc10ad5ca94f7fac0deb68bcd2982f1bfaf2441150e8635b5d3e08"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e19f11fd1d2b9032f9140f73ccaa032a501d0f3e2a998fd595cb6805c3264d7b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "650f1aa33d3127035f50f27de86bece392ea0ac6d8d37612cb6af4042c80482f"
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
