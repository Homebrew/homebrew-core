class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.2.tgz"
  sha256 "7975e22c376b5ec93e1ae044025f198304687a75ac8eec7a53c74b2da8e44428"
  license "MIT"

  bottle do
    manifest_sha256 "ced740bd8db276a47b7e6bfd85119492bc7b39ebfc0954c66387c54e964776e0"
    sha256 cellar: :any_skip_relocation, all: "0057836dddad44e6ab59ae815a79b53d293c526cecfeada99bb22a8667f3cfd1"
  end

  depends_on "node"

  allow_network_access! :test

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ctx7 --version")
    assert_match "Not logged in", shell_output("#{bin}/ctx7 whoami")
    system bin/"ctx7", "library", "react", "hooks"
  end
end
