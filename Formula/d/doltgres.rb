class Doltgres < Formula
  desc "Dolt for Postgres"
  homepage "https://github.com/dolthub/doltgresql"
  url "https://github.com/dolthub/doltgresql/archive/refs/tags/v1.5.6.tar.gz"
  sha256 "24f7fea0bb516d0acaf66160da9c9b3f5e7235a5b7b1d11c577c6cc5b777ffd7"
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
    manifest_sha256 "21ded036319b397cfdc2ddcd118885cd2fd45c2cb742689003f9e901022c3805"
    sha256 cellar: :any, arm64_golden_gate: "fbbbcecde34d83facfa65160de665e03e9756e89c97977f8b5ba9262f65664aa"
    sha256 cellar: :any, arm64_tahoe:       "31d2b63f55d240489b928db3367ae5073f7c00473e347b45b2d1497a112951ef"
    sha256 cellar: :any, arm64_sequoia:     "7db99ae5d9bde51ecf5daf038d1f453785b57617c3364c2d07c8e7b2740e3b29"
    sha256 cellar: :any, arm64_linux:       "0aad6b2a27749450d3e60b89453f9fa686cc53452ecc60d7eb1937e3c1e06502"
    sha256 cellar: :any, x86_64_linux:      "3af1c49bf606fc1b57a80949643dc5e882e007f19e67590efa7ff1995530fbf8"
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
