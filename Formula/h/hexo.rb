class Hexo < Formula
  desc "Fast, simple & powerful blog framework"
  homepage "https://hexo.io/"
  url "https://registry.npmjs.org/hexo/-/hexo-8.1.2.tgz"
  sha256 "3ba063de1fb6ecfe5ec79d1f9ac3e886deb2f7c3f0b93fd063b8e1ef11ff97d2"
  license "MIT"
  head "https://github.com/hexojs/hexo.git", branch: "master"

  bottle do
    manifest_sha256 "906cf1520c55a7a59969d4cfe947cf64be77b51c26212de1547d95e5ca987ccc"
    sha256 cellar: :any_skip_relocation, all: "7f0acb92d2031af07571b7cb9693a3639729a7cc2e89e60876acbb13ed3b4158"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove optional fsevents (for chokidar) to make an all bottle.
    # This was default when scripts were run due to `node-gyp rebuild` failing
    rm_r libexec/"lib/node_modules/hexo/node_modules/fsevents" if OS.mac?
  end

  test do
    output = shell_output("#{bin}/hexo --help")
    assert_match "Usage: hexo <command>", output.strip

    output = shell_output("#{bin}/hexo init blog --no-install")
    assert_match "Cloning hexo-starter", output.strip
    assert_path_exists testpath/"blog/_config.yml"
  end
end
