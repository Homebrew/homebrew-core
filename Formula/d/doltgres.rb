class Doltgres < Formula
  desc "Dolt for Postgres"
  homepage "https://github.com/dolthub/doltgresql"
  url "https://github.com/dolthub/doltgresql/archive/refs/tags/v1.5.4.tar.gz"
  sha256 "f1c0a0018c41f961aa6a535db512e3697533ee8ac53a10054686186ed92384a8"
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
    manifest_sha256 "922ba32aec79added8e66ce54d4efd5eb81552afd748c4b6d861d330b4035944"
    sha256 cellar: :any, arm64_golden_gate: "ce925351529c2702e91887c16d505f68ebaf4b1c6b69a00863750b4f9067b604"
    sha256 cellar: :any, arm64_tahoe:       "52db5e00b64559476f24e8a6f5dad89f7e57952d33fea9b4f89a07329ea98ef0"
    sha256 cellar: :any, arm64_sequoia:     "502fe253e07838c42261175e990ec9dee404a82e70714245206b4465e890abc6"
    sha256 cellar: :any, arm64_linux:       "71b6e065fb9e3db33bc7a088fcd5d5a61af3726901bb5cff19c004e13b8ed66a"
    sha256 cellar: :any, x86_64_linux:      "929b354aea4ad3118bf1d82959e023eaadd594a3c5cf5883958efaee5de3003c"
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
