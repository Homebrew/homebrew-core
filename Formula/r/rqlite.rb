class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.10.0.tar.gz"
  sha256 "d56df1ca836d80c35fde6c21aa4db8fa35b45ee8d8647fbbf9358bb6a88f9116"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "20ddaf9693191033076621bdd282ab659650a0bbed9037ef6756c7228870e455"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b61bd86f21d86cc5d4bf8dd8e3e6e365e63539be33ace850fe16c3a57086bf7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "674faa9bc6d883cad6895befac127489ed3c8c00bc87ce5a91074e077ea265b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec9891fe89c6b3b0b38251860b0cb0fe6739fe429a29ced426d8563f3205e928"
    sha256 cellar: :any,                 arm64_linux:       "5da3becd784e9f99632473da01a449df3adffb4a66720e2a24203ee4752b0b5d"
    sha256 cellar: :any,                 x86_64_linux:      "909104bb96d7c892638a83ce878cd5c7eab3d23076c05fa1b501c5ac186ec553"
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
