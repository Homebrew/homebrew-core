class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.11.0.tar.gz"
  sha256 "bd984602b946d0f84278fa9b01f1d0ef9b2a3a94189f3bb5dcc47e275fddd52d"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "08acd71ea0216aad4d0034de537080a0b9c1bd7e6cb78d7c85b8a56e896d5635"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "04da7bfb3652744ee66efc09edbdb9cb2fb1d78603a1ebac27e0e1aafbb785d7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ab98c77b0ca7a6be680122d2eeadda22d8c946a8d9cf5ce76cc66d37c1627423"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "542357129ce6f3f57c79ef215b17693acf0aa6c8ff41926e2a4854351dbf86a0"
    sha256 cellar: :any,                 arm64_linux:       "bc1b977291ea09b99693e0e08f33126e130ff609c3162611047244a0167083c4"
    sha256 cellar: :any,                 x86_64_linux:      "7c64149f38cd39660aa027b5fa64619499ba3f6e1ef6e5f987117ae1d159c7ea"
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
