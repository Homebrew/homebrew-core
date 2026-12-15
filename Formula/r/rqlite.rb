class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.10.2.tar.gz"
  sha256 "16eaa5154b483fab7a62f96fa130a004e6ebdda3a1365d0393919bcbff8b0051"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "0b8c9a38ecf6df92722b1339986b6f88be93d1a566415e3c6b2fc03cd16aebf7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dafa6ba0a33c6cb068b6ac778dbc82f601a06b6964f46ed84d079a16f5ddc2ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92bd9a4c088592e33b3f3063b38fab42cfab99cd6bd014492175b733c8476849"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3599c43bb6f17e95188f5a7ffef785776997dede8f88d8fa4464b63097248b9c"
    sha256 cellar: :any,                 arm64_linux:       "10ee8ff4b1e4b48a107ac7f58996a27c62091ab73727c8e39eadaf46fca59d7e"
    sha256 cellar: :any,                 x86_64_linux:      "ef5af4c9c50564bb5d9ae85ada03088f487c0783d8c4d2a6fe81a5f07bbf70de"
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
