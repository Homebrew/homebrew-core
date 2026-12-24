class Doltgres < Formula
  desc "Dolt for Postgres"
  homepage "https://github.com/dolthub/doltgresql"
  url "https://github.com/dolthub/doltgresql/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "ceb927fdbbe07f5800f4effb87c4c3b8a87da38dcbf2e1b842886233b8ef73c0"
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
    manifest_sha256 "c01350e4f9a841205cc9ed2f1ecc8cf5d5d871db9e34cd50199afca66171d09d"
    sha256 cellar: :any, arm64_golden_gate: "c44ae3c9444039a1be3552d80871983ad2a529ad0f704521659dfc96ab451ccd"
    sha256 cellar: :any, arm64_tahoe:       "1c8ccb4dc254a519b4675d5acb2ddd13ea5e27332be24cf6cb78e4c6c0c121b0"
    sha256 cellar: :any, arm64_sequoia:     "9e1f02cb67271f2cb3de3190b7c5e553872e942a67842bafe32c19697fcd0527"
    sha256 cellar: :any, arm64_linux:       "36fd205f83502d321b80cc6722f6ac1fa35403cedabb608937b1f91a538ec5d0"
    sha256 cellar: :any, x86_64_linux:      "f2f5292a8655460a7322229da38f46ece6dbd88062af4c9172ca54d8ab8e5c8f"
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
