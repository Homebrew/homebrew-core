class Rqlite < Formula
  desc "Lightweight, distributed relational database built on SQLite"
  homepage "https://www.rqlite.io/"
  url "https://github.com/rqlite/rqlite/archive/refs/tags/v10.11.2.tar.gz"
  sha256 "ad0e770be4d79ab9ac3fc9bc9905997eb7374f3904dfee6045266cd3729bd351"
  license "MIT"
  head "https://github.com/rqlite/rqlite.git", branch: "master"

  bottle do
    manifest_sha256 "fc3a2b0a607b78ac19fe321be46ddd4811d541ec60addc04d494554a82175c98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2faaa7f68b1a2cd9a5fe87a7f86c9d56049732045b1ac6d650b0df0439fbf5c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3348e7c6d72e7d08c89e1de138bf743f9afad0afc3267e6c168bd3fed3e66df4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f5b74c075af0602caed8d1dda53f574be036c09f59d27b7835549c8eb297058e"
    sha256 cellar: :any,                 arm64_linux:       "aab558fb7fe718d119154bd15797cb9387e93e4a30905aece1ce7fa7e0abcc81"
    sha256 cellar: :any,                 x86_64_linux:      "386272af26b8d255ef7fa464c2f27eca609e6179248b0c9c28a002a74c9af3c4"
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
