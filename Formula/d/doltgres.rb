class Doltgres < Formula
  desc "Dolt for Postgres"
  homepage "https://github.com/dolthub/doltgresql"
  url "https://github.com/dolthub/doltgresql/archive/refs/tags/v1.5.5.tar.gz"
  sha256 "c411a40bcb7da377156be9df7c165757d3cdee6a41c25d4763df0f534ad1c7df"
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
    manifest_sha256 "07e4592b20e2b61a46a10d9226c00e015888cb1c90932d49699ba9b413027dc4"
    sha256 cellar: :any, arm64_golden_gate: "e9f12699bcd277c45fb4f0cb236ec154e5b8aa06e22a9707e61eec15e3677000"
    sha256 cellar: :any, arm64_tahoe:       "02c77b302cb0cfdff0ba307c73fa22c24a3da71e4a1caffee10ce62825dbd1b6"
    sha256 cellar: :any, arm64_sequoia:     "da926454df7ef5be1b3076c0ea80c08a875333e8ab08bf901ac8d67e29973f7e"
    sha256 cellar: :any, arm64_linux:       "530ce0fda429892d63384c8e9760039adda92c1a73bcede955d852134549dc4b"
    sha256 cellar: :any, x86_64_linux:      "92e63d59751fcdfe7c98dfa2a003c9947f51f40853e277f45d9d320a68e60ccc"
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
