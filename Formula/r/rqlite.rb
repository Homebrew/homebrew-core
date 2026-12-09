class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.9.0.tar.gz"
  sha256 "9ff6b5923ced5e06e0a932b3231f3045a43ad116d2ed3c1ec1c14173be535c09"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "d451039b1eaea9dff4c2b239cd2a7ccf77f9e312a699cb9ab44d648dcae74b33"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c712656f3c23c3235f11fc6311bf9a23b9ffb8a689934ac4235f8f7012f2d7ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cecff3494f57971815b973af94e0c382a0b7efb209ded40d7787f43f87dfdceb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15e893883d3dd4a4ab2acfd89f4bab3b7504b42e97f659fad30550bca0a94fd7"
    sha256 cellar: :any,                 arm64_linux:       "fb4dd9e1979d3d6bb551f9d4fa3b094665163bc58596bad7eb7a4236c04e97ec"
    sha256 cellar: :any,                 x86_64_linux:      "47ac0ff763415de08a8b6acb21008c90df3b6dd7c933bb901579137be1942ede"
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
