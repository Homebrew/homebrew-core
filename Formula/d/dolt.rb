class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.1.tar.gz"
  sha256 "6f7f03dbb1c369456bb35d6c10a0cecf2ce593ca1f81156ec9d7e4fc26af14c1"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e269c928dc3484c9b3bfe894a575a82e767f8ff9225b620eb0d9e344f93c4cc9"
    sha256 cellar: :any, arm64_golden_gate: "868d004f8f1a0af6f24041e6fb244dfc312656f2b68fab097d634fca2178ba74"
    sha256 cellar: :any, arm64_tahoe:       "5ec6a581422908b4ba00cad10e796c9d878dd47b6fca21cc8117ed6ef4d528f2"
    sha256 cellar: :any, arm64_sequoia:     "f4f6314e5c35acf5ed3ead3d37fceabf56df30a7e1459ba1e6fa9a4fbe1bf025"
    sha256 cellar: :any, arm64_linux:       "1eece880d14281c2336d115037b28b179d97b4232f368673b29910058938acb2"
    sha256 cellar: :any, x86_64_linux:      "01060bbc00c1d1489092fa0ba874492af232b45b3ad0ef175364c9cb42194cca"
  end

  depends_on "go" => :build
  depends_on "icu4c@79"

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "go"
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    system "go", "build", "-C", "go", *std_go_args, "./cmd/dolt"

    (etc/"dolt").mkpath
    touch etc/"dolt/config.yaml"
  end

  service do
    run [opt_bin/"dolt", "sql-server", "--config", etc/"dolt/config.yaml"]
    keep_alive true
    log_path var/"log/dolt.log"
    error_log_path var/"log/dolt.error.log"
    working_dir var/"dolt"
  end

  test do
    ENV["DOLT_ROOT_PATH"] = testpath

    mkdir "state-populations" do
      system bin/"dolt", "init", "--name", "test", "--email", "test"
      system bin/"dolt", "sql", "-q", "create table state_populations ( state varchar(14), primary key (state) )"
      assert_match "state_populations", shell_output("#{bin}/dolt sql -q 'show tables'")
    end
  end
end
