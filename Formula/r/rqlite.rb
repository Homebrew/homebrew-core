class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.11.1.tar.gz"
  sha256 "04f013eb993c98412956e7fb29394f4046c2f2c7ec5b1494941d9963e75ecdff"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "2f8073177d1eb10dba652881fddba8834fbec7a633e57ec39a767e9552439583"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d2682ec6221499e56c4486b35747b205fa38a361f111874ef9f36d62ea4dd20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f67111110c527ee3dc9edb57184ab48035bbce4b5edbbcdbdfd77f4f8ad449a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "52fcd9e83ac6a53cafa0d47cc468df1e1b38ba68ebe818243b7c05c704138f17"
    sha256 cellar: :any,                 arm64_linux:       "791d442b31d6b00d849457f4875e366c48a1997858709fa3ffe9879c2157dcfe"
    sha256 cellar: :any,                 x86_64_linux:      "52f047bdf1f3ad12007807e75e8a0a387e9d39668067c14df53203244876613c"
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
