class Portless < Formula
  desc "Replace port numbers with stable, named local URLs for humans and agents"
  homepage "https://portless.sh"
  url "https://registry.npmjs.org/portless/-/portless-0.19.0.tgz"
  sha256 "3740c752ce660fd685b13f5e38bccd0439b3ee9041d2b5de5ff1a0573e4ad3a8"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "164d6041192b0ac540eeb38c8da69caff0cb0270687c9a729e9117eef0282ff3"
    sha256 cellar: :any_skip_relocation, all: "e3c1e2aa14c639b25c2deb6f9a36eed5d95858d5972ea7d2aa325b4ea2c15b49"
  end

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["PORTLESS_STATE_DIR"] = (testpath/".portless").to_s
    ENV["PORTLESS_PORT"] = "1355"
    ENV["PORTLESS_HTTPS"] = "0"

    assert_match "myapp.localhost -> 127.0.0.1:4795", shell_output("#{bin}/portless alias myapp 4795")
    assert_equal "http://myapp.localhost:1355", shell_output("#{bin}/portless get myapp").chomp
  end
end
