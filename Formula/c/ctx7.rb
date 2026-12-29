class Ctx7 < Formula
  desc "Manage AI coding skills and documentation context"
  homepage "https://context7.com"
  url "https://registry.npmjs.org/ctx7/-/ctx7-0.13.9.tgz"
  sha256 "90c32ad0c7a005c71591c036b560bedd2952593aefeb36344e46fbbbc042e09a"
  license "MIT"

  bottle do
    manifest_sha256 "096676c5cc85f003a52a7cc44525d5154740cbf60bb094c9d1103395c68cfa41"
    sha256 cellar: :any_skip_relocation, all: "675b6cae9364009e819583cc527065d55aefc75c2623307c7588247d71da6925"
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
