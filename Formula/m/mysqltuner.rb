class Mysqltuner < Formula
  desc "Increase performance and stability of a MySQL installation"
  homepage "https://mysqltuner.com/"
  url "https://github.com/jmrenouard/MySQLTuner-perl/archive/refs/tags/v2.9.5.tar.gz"
  sha256 "4a49de9ae9fe599efddde6d8f184349eec54955a68215bc0072021f383e98c81"
  license "GPL-3.0-or-later"
  head "https://github.com/jmrenouard/MySQLTuner-perl.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4a7c0088cece55e610e563613212a233601efa7f7d9df7b6e8c230b364ac8f76"
    sha256 cellar: :any_skip_relocation, all: "fa53e1ed35aa6d7bdbb78ed041d18f357443c4b2d4ffdd785aba830a856317a8"
  end

  deny_network_access!

  def install
    bin.install "mysqltuner.pl" => "mysqltuner"
  end

  # mysqltuner analyzes your database configuration by connecting to a
  # mysql server. It is not really feasible to spawn a mysql server
  # just for a test case so we'll stick with a rudimentary test.
  test do
    system bin/"mysqltuner", "--help"
  end
end
