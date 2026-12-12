class Pgstream < Formula
  desc "PostgreSQL replication with DDL changes"
  homepage "https://github.com/xataio/pgstream"
  url "https://github.com/xataio/pgstream/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "56a294ecc508d0eb708b99ac984580575871a504785d777b3f04c4c044dd0bea"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "13d967eee64d8ffb39e867b1b8e2a3b62ff54586bf9615b84e9db3023e611d3b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31eb970c2f7fdfb70ae915ced40a8129412d0900b4c47a3ffd4775fcf411ca40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d9cb075b6a4d13864561d7e34a749a070493dec75eaa94a0865bcfe820e485eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9439ffc9f47cf71e38034c8cb8b9e620ab1d84cfe38a2a8f37f215b00f05317a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d3096a0a3db819949ece2735f3176e5c237f0d80482793b9a7a79d354c082eba"
    sha256 cellar: :any,                 x86_64_linux:      "ade245c2ad8d7a8ff64cc743997a18da16a2ab94c4cf9e401ccbb228ddf8ec8c"
  end

  depends_on "go" => :build
  depends_on "postgresql@19" => :test
  depends_on "wal2json" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/xataio/pgstream/cmd.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"pgstream", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pgstream --version")

    ENV["LC_ALL"] = "C"
    ENV["PGDATA"] = testpath/"test"

    pg_ctl = formula_opt_bin("postgresql@19")/"pg_ctl"
    port = free_port

    system pg_ctl, "initdb"
    (testpath/"test/postgresql.conf").write <<~CONF, mode: "a+"
      port = #{port}
      shared_preload_libraries = 'wal2json'
      output_plugin_libraries = 'pgoutput, test_decoding, wal2json'
      wal_level = logical
    CONF
    system pg_ctl, "start", "--log=#{testpath}/log"

    begin
      url = "postgres://localhost:#{port}/postgres?sslmode=disable"
      system bin/"pgstream", "init", "--postgres-url", url
    ensure
      system pg_ctl, "stop"
    end
  end
end
