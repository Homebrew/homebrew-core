class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.3.tar.gz"
  sha256 "9c31135a044ac15bb2462d09317c9f3b4df75e824a434f175a062bff2b5d1d43"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4da2fb90d1f1334fa9d85ea6f7da0940c0069300e9c123cbbcc15cff97b155cd"
    sha256 cellar: :any, arm64_golden_gate: "5a6adfea8dcdeb632689303d0455e12e2b5a5ea9917c814005cd665c993db283"
    sha256 cellar: :any, arm64_tahoe:       "cb976a36adc8d1ba179a9efa90f07acb0cdbb4c4e68a42d90b7a98170d746e2c"
    sha256 cellar: :any, arm64_sequoia:     "aafb93570066792c52b963c2dcf7212da5f46c57aafa6a9f715837b031b055ab"
    sha256 cellar: :any, arm64_linux:       "06cdbcef0627a759d98148592b2eeefedcf1bee8a6f1c71923c9805637668296"
    sha256 cellar: :any, x86_64_linux:      "e361cc45e5aca2015bcb0303d50a3e8a55c7e9324fb92c86d358105e50b284a1"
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
