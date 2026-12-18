class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.5.tar.gz"
  sha256 "c7c8feb0d44f5fab6895ff7a10696bde7f835dd708823e6193a6153a6ffe112d"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a98209ea794ffa07b6007130d5a414bb6685c75277d65121057e6f237ab7c9d2"
    sha256 cellar: :any, arm64_golden_gate: "3487df81b4f7b0dca154a06c85086e3ec5d6978eeea4995fb268de427f64072b"
    sha256 cellar: :any, arm64_tahoe:       "ab94f878a4054211bc6518f8cd1a74affe8c5e81464e9ca39ab82f3c41896af6"
    sha256 cellar: :any, arm64_sequoia:     "d739dcf0355ca54b21c469f2fb7120d23440b0c33e7b48ed2667117f24cf20b3"
    sha256 cellar: :any, arm64_linux:       "e759aca2b51d18d9071e2dceed6c4421a019a0d66b92a2f0f9796cea1f703532"
    sha256 cellar: :any, x86_64_linux:      "7607271aa4759e67cca1c085e0baa22ad44d1b141af95575d9da639c19009d64"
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
