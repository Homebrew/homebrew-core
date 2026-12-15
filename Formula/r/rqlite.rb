class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.10.1.tar.gz"
  sha256 "98d793b072e63651e8c25772eb00a25eec0ba55c2930557e7e5d7a6379b3d8f8"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "a600d43dc46950b620db6e8cebad32aeb8e8947ecce32d120d9c40c1bbcac235"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab70bbbf13a1fe1f755dfbb8c3982c7737eb274647997182e488c521dd7fc94a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ea8f2c195d3e6102b4a9e6d9acf9d05d64eddb11e3ddd331408cb9415d63f35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3b605e8419a0da757289ced0b8669863d2e7dcbc8ac512ffdbdd764c774cfb65"
    sha256 cellar: :any,                 arm64_linux:       "1a77940e0b475581de3eef16f2ffd19502bbf5ae5ef6238aa712b8f49bcb5e40"
    sha256 cellar: :any,                 x86_64_linux:      "9cc70b73437ee84af63d9a987024f69d5317fcc348f4a6de838e12bf265b10ec"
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
