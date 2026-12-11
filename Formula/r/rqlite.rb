class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.10.0.tar.gz"
  sha256 "d56df1ca836d80c35fde6c21aa4db8fa35b45ee8d8647fbbf9358bb6a88f9116"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "230f9c05c6c9051e2247afdc037eeedfbcd8d9991d904d35a98a1493a4a444ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "abcc48981a00a7a17a1a71819c63806f2e27155da4964ba45aa4a65dd3869a1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a63e4a31399d7a8b0af2ff5a237c3ff22ae82d6894843a0de2dd41e76e8a7af"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f63016bfa171b156b3d88ecfd8363f9c66297de9b452c7b6ef514b427d367f99"
    sha256 cellar: :any,                 arm64_linux:       "c966382413156c5796f486c2fda320e6adc127704de22447a63e3d942075fe75"
    sha256 cellar: :any,                 x86_64_linux:      "e53c84a0c0d9b4f379dc3e6d8a68a28c6a864815432ecfea94ef65f0ce5965f6"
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
