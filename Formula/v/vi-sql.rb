class ViSql < Formula
  desc "Terminal UI for SQL databases"
  homepage "https://vi-sql.com"
  url "https://github.com/kopecmaciej/vi-sql/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "97cb4db898f70f17488b601180e3c246aff494172c6282b5a5852c6f620c795f"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "145442aa44ec9c28ed92e46229051ebc3c68842aae697c7acfb729208c77cf2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86ffb1fb8d46af86c9fe19b797a369a3753ad2416bbe2b214bc09799dec2521f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "86ffb1fb8d46af86c9fe19b797a369a3753ad2416bbe2b214bc09799dec2521f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86ffb1fb8d46af86c9fe19b797a369a3753ad2416bbe2b214bc09799dec2521f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3fe3fee463703ba47eb4b9aff26240b166a746cae58f4fbdf0be8565bacd2b2c"
    sha256 cellar: :any,                 x86_64_linux:      "1c9761dedcec58a9b050ebb4a54c71f2cb3fae5d1287ab3e5aeb4d2c26dacdb4"
  end

  depends_on "go" => :build

  uses_from_macos "sqlite" => :test

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/kopecmaciej/vi-sql/internal/build.Version=#{version}")
    generate_completions_from_executable(bin/"vi-sql", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vi-sql --version")

    test_db = testpath/"test.db"
    sql = <<~SQL
      create table students (name text, age integer);
      insert into students (name, age) values ('Bob', 14);
      insert into students (name, age) values ('Sue', 12);
      insert into students (name, age) values ('Tim', 13);
      select name from students order by age asc;
    SQL

    assert_match "Tim", pipe_output("sqlite3 #{test_db}", sql)

    ENV["TERM"] = "xterm"
    output_log = testpath/"output.log"

    require "expect"
    require "pty"
    PTY.spawn(bin/"vi-sql", "--reset-master-password", "--connect", "file:#{test_db}", "--jump", "main.students",
              [:out, :err] => output_log.to_s) do |r, w, pid|
      r.expect "SQL Editor Normal", 5
      w.write "\x03"
      sleep 2
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      r.close
      w.close
      Process.wait(pid)
    end

    assert_match "Master password is not configured", output_log.read
  end
end
