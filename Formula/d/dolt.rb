class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.7.8.tar.gz"
  sha256 "62d331ff6dcc637fdba212e4f34eb7f62ddaa6a00b40e8cf27e29870f7f868fb"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "50ae0c37ad5cf942b6cea271408200ad8e51050b9b176878e4636e74f995b7cf"
    sha256 cellar: :any, arm64_golden_gate: "1eb6f43ad177fe30d5b698f8dcf6d678198771f1163a5168b0dae5a3d0b6f562"
    sha256 cellar: :any, arm64_tahoe:       "22d7b1599d80081e9c4732047d532004e6d3e134b663be949b395671cfdea15d"
    sha256 cellar: :any, arm64_sequoia:     "7ae67f717ecf396525734cbe1eafb5b6ffc736230392dbf15145c79a06155473"
    sha256 cellar: :any, arm64_linux:       "6aada2951b7cae4a390c840eea7afd40b68f7b77cafbab1dae009a6e197f8c9b"
    sha256 cellar: :any, x86_64_linux:      "a88172f11cada427ecd0f6a20e5a8640e0e66d51c6479399a11d387e8eb28405"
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
