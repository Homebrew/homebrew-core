class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.8.1.tar.gz"
  sha256 "b18cd5699f8b930c40eff1c6afb39488a1fe5e3ab228b359f213945e2f1bdc74"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "98e5fe78c5f456db0a1367c3af1f2233c19b6df96a9397f9b39cefe39ebe8fa3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c37ce53b8bd608865993c1cdef9f58f3b16bbba7aa1d4e52b5020a5cbfc32fa9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "addc7477ee16447f4d7dd7dff0b4447baf12469d20403bfe7d0be1ac87ce95d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b070ee5ff58579425898a1f80af995c65b785160ba94cd9f44d5c0d38be9d35"
    sha256 cellar: :any,                 arm64_linux:       "be575fb394ef32718d9411d654ec39c5839cef76b05d0260d08f3275c86bf580"
    sha256 cellar: :any,                 x86_64_linux:      "b2eefc92c352f80631fd8bd9e366a31be47bcb5433ef90511359b536166e4bee"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required (for go-sqlite3)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    version_ldflag_prefix = "-X github.com/rqlite/rqlite/v#{version.major}"
    ldflags = %W[
      #{version_ldflag_prefix}/cmd.Commit=unknown
      #{version_ldflag_prefix}/cmd.Branch=master
      #{version_ldflag_prefix}/cmd.Buildtime=#{time.iso8601}
      #{version_ldflag_prefix}/cmd.Version=v#{version}
    ]
    %w[rqbench rqlite rqlited].each do |cmd|
      system "go", "build", *std_go_args(ldflags:), "-o", bin/cmd, "./cmd/#{cmd}"
    end
  end

  test do
    port = free_port
    test_sql = <<~SQL
      CREATE TABLE foo (id INTEGER NOT NULL PRIMARY KEY, name TEXT)
      .schema
      quit
    SQL

    spawn bin/"rqlited", "-http-addr", "localhost:#{port}",
                         "-raft-addr", "localhost:#{free_port}",
                         testpath
    sleep 5
    assert_match "foo", pipe_output("#{bin}/rqlite -p #{port}", test_sql, 0)
    assert_match "Statements/sec", shell_output("#{bin}/rqbench -a localhost:#{port} 'SELECT 1'")
    assert_match "Version v#{version}", shell_output("#{bin}/rqlite -v")
  end
end
