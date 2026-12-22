class Dolt < Formula
  desc "Git for Data"
  homepage "https://www.dolthub.com"
  url "https://github.com/dolthub/dolt/archive/refs/tags/v2.9.0.tar.gz"
  sha256 "bfb4a9243d5db24735951741d69ee29537a4bced3ea81ed8ea2221b158d2ee8d"
  license "Apache-2.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/dolthub/dolt.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "22e2bf1a4b193ccdef31210e333bfa73a6972c246034a49cca8fd5b6b7344223"
    sha256 cellar: :any, arm64_golden_gate: "f20199329de6ccfee22cfd8c2267124ce2856e36be4162c2d617232a85351b0b"
    sha256 cellar: :any, arm64_tahoe:       "a946ae5b27630afb606f3bc13d2f0c90e7da0b66d1a0a5cdca99f9452aca5af5"
    sha256 cellar: :any, arm64_sequoia:     "b032e6249912cbe370cb84c1fdbf4873ec928c1f4406d674ded072be4a86d42f"
    sha256 cellar: :any, arm64_linux:       "b72338d8f9e5f47f4812874dc63037b5ca5da3955f86cdc36bbb1cc6f29b6aca"
    sha256 cellar: :any, x86_64_linux:      "987c7938720af146ade976f9a62929cb486b9a2744789e0c9c2551a816569928"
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
