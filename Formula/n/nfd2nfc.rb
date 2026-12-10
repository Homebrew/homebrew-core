class Nfd2nfc < Formula
  desc "Convert filesystem entry names from NFD to NFC for cross-platform compatibility"
  homepage "https://github.com/elgar328/nfd2nfc"
  url "https://github.com/elgar328/nfd2nfc/archive/refs/tags/v3.0.2.tar.gz"
  sha256 "ab5961ab5ee34a23f343eec82a927fdbecd508b7e4b2210e982acd74561bab99"
  license "MIT"
  head "https://github.com/elgar328/nfd2nfc.git", branch: "main"

  bottle do
    manifest_sha256 "ffbe2876301db9681d48ca72710ba3f3fec8dfd35f8375c9c0933237d3049377"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17f2d56c5fea900ab421a952bc9071994cc2688ebb28936d0d52e2e10587b9ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9331d73067be6775485998fc445eb3aa7fbbea6e2e201549c074937edb43667f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2637122caf0364cfc397c4ad1d1579814aa1046cb9678adc1eff5a768c39a5c2"
  end

  depends_on "rust" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "nfd2nfc")
    system "cargo", "install", *std_cargo_args(path: "nfd2nfc-watcher")
  end

  test do
    # 1. Version checks
    assert_match version.to_s, shell_output("#{bin}/nfd2nfc --version")
    assert_match version.to_s, shell_output("#{bin}/nfd2nfc-watcher --version")

    # 2. Watcher functional test
    watch_dir = testpath/"watch"
    ignore_dir = watch_dir/"ignored"
    mkdir_p ignore_dir

    config_dir = testpath/".config/nfd2nfc"
    mkdir_p config_dir
    (config_dir/"config.toml").write <<~TOML
      [[paths]]
      path = "#{watch_dir}"
      action = "watch"
      mode = "recursive"

      [[paths]]
      path = "#{ignore_dir}"
      action = "ignore"
      mode = "recursive"
    TOML

    with_test_process(bin/"nfd2nfc-watcher") do
      sleep 2

      # NFD name: Korean "가" decomposed (ᄀ + ᅡ)
      nfd_name = "\u{1100}\u{1161}"
      # NFC name: Korean "가" composed
      nfc_name = "\u{AC00}"

      # File in watch_dir should be converted NFD→NFC
      (watch_dir/nfd_name).write("test")
      sleep 1
      assert_path_exists watch_dir/nfc_name

      # File in ignore_dir should NOT be converted (remains NFD)
      (ignore_dir/nfd_name).write("test")
      sleep 1
      assert_path_exists ignore_dir/nfd_name
    end

    # 3. TUI Config tab test
    require "pty"
    mkdir_p testpath/"Library/LaunchAgents"
    # Pre-create dummy plist so TUI skips launchctl bootstrap
    (testpath/"Library/LaunchAgents/io.github.elgar328.nfd2nfc.plist").write("")

    PTY.spawn(bin/"nfd2nfc") do |r, w, _pid|
      # Switch to Config tab, delete both entries, save, quit
      "2ddsq".each_char { |key| w.write(key) }
      begin
        r.read
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    end

    # All entries deleted — no [[paths]] should remain
    refute_match "[[paths]]", (config_dir/"config.toml").read
  end
end
