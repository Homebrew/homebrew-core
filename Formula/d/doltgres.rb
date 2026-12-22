class Doltgres < Formula
  desc "Dolt for Postgres"
  homepage "https://github.com/dolthub/doltgresql"
  url "https://github.com/dolthub/doltgresql/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "5f49f6fc3cc6374593a4009959fc965d12eb4819dfd8a82ec87d8755aa2b18b2"
  license "Apache-2.0"
  head "https://github.com/dolthub/doltgresql.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c110b946d3282843fd1863ebf9d2c73c45a0bf1714d094c6abd2bb245f9b497b"
    sha256 cellar: :any, arm64_golden_gate: "cb0d6c95db67d77d4b10dbec6d8f3ef93db78279a9e2128da12c4ea7a2da3873"
    sha256 cellar: :any, arm64_tahoe:       "f8e028d5d41871924bd4f299c49a4a57c93b66a6145db01616be7e34d55cb4ed"
    sha256 cellar: :any, arm64_sequoia:     "5562efef56b1a73871c1631cc4fedbf4eafda584343c013d00df807cc1b5e520"
    sha256 cellar: :any, arm64_linux:       "e1179f4e9621051e59190043e2f3df8fd1a3130d7a76d07df6babd59f9115234"
    sha256 cellar: :any, x86_64_linux:      "9c9e641e164c2225bc4ff5fd2eb9e008467bf80daa94318561b721f22ee6f448"
  end

  depends_on "go" => :build
  depends_on "libpq" => :test
  depends_on "icu4c@79"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "./postgres/parser/build.sh"
    system "go", "build", *std_go_args, "./cmd/doltgres"
  end

  test do
    port = free_port

    (testpath/"config.yaml").write <<~YAML
      log_level: debug

      behavior:
        read_only: false
        disable_client_multi_statements: false
        dolt_transaction_commit: false

      listener:
        host: localhost
        port: #{port}
        read_timeout_millis: 28800000
        write_timeout_millis: 28800000
    YAML

    with_test_process(bin/"doltgres", "--config", testpath/"config.yaml") do
      sleep 5

      psql = formula_opt_bin("libpq")/"psql"
      connection_string = "postgresql://postgres:password@localhost:#{port}"
      output = shell_output("#{psql} #{connection_string} -c 'SELECT DATABASE()' 2>&1")
      assert_match "database \n----------\n postgres\n(1 row)", output
    end
  end
end
