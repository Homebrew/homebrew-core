class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.7.9.tar.gz"
  sha256 "43e016f68278344faaf3c112d9366a90f9e0be397638db1ad9c5ca44ed8e404f"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c270274c43270d18280cade676122faebb53e53b253218977284adf3ae4e6317"
    sha256 cellar: :any, arm64_golden_gate: "172b2a7eb0747ce7de15504f268fd29b4ee6fe51badad9af17e089d2437dfe88"
    sha256 cellar: :any, arm64_tahoe:       "26986fa13da61451e5195d692fedfa507bb76e8b65c97b2eff04cfbefc830b8e"
    sha256 cellar: :any, arm64_sequoia:     "e4c77ba5e880ce15a9876cc261d9ae92fd69aeeab05e081c41adf134a73e41b0"
    sha256 cellar: :any, arm64_linux:       "6e00c4f328d295d038a1c33fd3bd850ac1b8bba8fd61410c867bc0f928760911"
    sha256 cellar: :any, x86_64_linux:      "34448afac9f9d68f116385d741a4b8151cf763cc153ea5b5b310e21d0d6392eb"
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
