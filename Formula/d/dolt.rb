class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.8.6.tar.gz"
  sha256 "99b3b1e031a1f2bd0b5aa49b45559761ade44d4835be8a97ffca0b8911a2d9a7"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "08e543815dcecba53c8b3e8184e77dacb566f4a644520ad5be650438a49a3392"
    sha256 cellar: :any, arm64_golden_gate: "3b9c14c30ab061be4f9a5954c7a402c0798da645488470e7a60a39c045ddee26"
    sha256 cellar: :any, arm64_tahoe:       "5a64edddec0e5dd7a0657d8127a775a62896e95737f05226ba7520b755fbee40"
    sha256 cellar: :any, arm64_sequoia:     "12629b7747ab5e8d0a8bd8fd0edcb358ddc65300ced966ab5cb9b21d31efe86b"
    sha256 cellar: :any, arm64_linux:       "28349d7d78bec29687c4b8f371c3328718b09cd42292c5a156e03c0d7ac25295"
    sha256 cellar: :any, x86_64_linux:      "42e7b823e4a89548b3bf11a2eb135a4db04dc36d222fbfe5197f4b9eb4641985"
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
