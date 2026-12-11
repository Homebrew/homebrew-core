class PyenvVirtualenv < Formula
  desc "Pyenv plugin to manage virtualenv"
  homepage "https://github.com/pyenv/pyenv-virtualenv"
  url "https://github.com/pyenv/pyenv-virtualenv/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "cbe485abbf05c3d2e8b3c6ae0babca361e173dcd73f76c8cffdc11b0273c7d83"
  license "MIT"
  version_scheme 1
  head "https://github.com/pyenv/pyenv-virtualenv.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "21c559d4667823070e514f7c621df68fff32fe09323664d781339ad647fb8e95"
    sha256 cellar: :any_skip_relocation, all: "ee63ed267269fbf5d37a77a7823ec5c301d13f799907ec4d13ceaa1bdb74b6b9"
  end

  depends_on "pyenv"

  # `readlink` on macOS Big Sur and earlier doesn't support the `-f` option
  on_big_sur :or_older do
    depends_on "coreutils"
  end

  deny_network_access!

  def install
    ENV["PREFIX"] = prefix
    system "./install.sh"
  end

  test do
    shell_output("eval \"$(pyenv init -)\" && pyenv virtualenvs")
  end
end
