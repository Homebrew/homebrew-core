class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.2.tar.gz"
  sha256 "6eb8ea583a5a30524c1d886f57e0da7244c8d4e5bd1fccd94fdc0686fc2832b8"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d31b7f4ecb6a58e2ca5f91b80b232b8f507c408bca5edd44c1e2356ae3e89ef1"
    sha256 cellar: :any, arm64_golden_gate: "aa29ecc4f9238ac00fb6a5835f542ea744b9da8e3aa36b2d72c5791c5f788131"
    sha256 cellar: :any, arm64_tahoe:       "006d3ff7758a91312ba68d815810352118e7d9143add501b461899e5efb0bfd4"
    sha256 cellar: :any, arm64_sequoia:     "ee0c53c45472399e1e81154047c90cb2f467318e3ed9c09395115791a2482313"
    sha256 cellar: :any, arm64_linux:       "eb464c8b343e3918a0415dc61b153ae14493218cd0847e42670d67fea6ef2aea"
    sha256 cellar: :any, x86_64_linux:      "241ec4543ac13c156f60b9da92e042f98e6ed586264cb5e9adb8cf3424adcc8b"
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
