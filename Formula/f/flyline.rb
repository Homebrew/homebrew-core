class Flyline < Formula
  desc "Supercharged Bash plugin replacement for readline"
  homepage "https://github.com/HalFrgrd/flyline"
  url "https://github.com/HalFrgrd/flyline/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "8b14afc1f271e0032f326689cc3e9556333cab647ef98f98f099b7c47b410990"
  license any_of: ["GPL-3.0-only", "MIT"]

  bottle do
    manifest_sha256 "6e37fb5ded3ce005c92efd65c18613d17d2ae1aa2b3afb1be139034f0da52201"
    sha256 cellar: :any, arm64_golden_gate: "02420c21561f96f841e5dec22b1ffd9a73f7eaa6aafedc46e07c9aa8282d82b4"
    sha256 cellar: :any, arm64_tahoe:       "066b5055b5c393e46e847d01185489ae16a6911e0d748b806d598fde34a34b28"
    sha256 cellar: :any, arm64_sequoia:     "25ee705e0af5d8c14a65cb4220c8ba7b6647bdcca6204b90cc2406d29da94005"
    sha256 cellar: :any, arm64_linux:       "f77d6047c7ee96f2b912a11f15baa8d58ff56a96ef8d4a9a101491add6490722"
    sha256 cellar: :any, x86_64_linux:      "a0d666b4a277a652ca43ac1bc0b296af4ac7fe0f340ef2a65d3cb1cc14b942c9"
  end

  depends_on "rust" => :build
  depends_on "bash" => :test

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    cargo_args = std_cargo_args.reject { |arg| arg["--root"] || arg["--path"] }
    system "cargo", "build", "--lib", "--release", *cargo_args
    (lib/"bash").install shared_library("target/release/libflyline") => "flyline"
  end

  test do
    require "io/console"
    require "pty"

    output_log = testpath/"output.log"
    PTY.spawn(formula_opt_bin("bash")/"bash", "--noprofile", "--norc", "-i",
              [:out, :err] => output_log.to_s) do |r, w, pid|
      r.winsize = [80, 130]
      w.puts "enable flyline"
      w.puts "flyline version"
      w.puts "flyline changelog"
      w.puts "exit"
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      r.close
      w.close
      Process.wait(pid)
    end

    output = output_log.read
    assert_match "Changelog", output
    assert_match version.to_s, output
  end
end
