class Purple < Formula
  desc "Terminal SSH manager and SSH config editor"
  homepage "https://getpurple.sh"
  url "https://github.com/erickochen/purple/archive/refs/tags/v4.6.0.tar.gz"
  sha256 "791b6341b36a738b5e033aa5b7271b2e4c9975999e116a5a3a704d84a4c88edc"
  license "MIT"
  head "https://github.com/erickochen/purple.git", branch: "master"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"purple", "--completions")
  end

  test do
    (testpath/".ssh").mkpath
    (testpath/".ssh/config").write <<~EOS
      Host brewtest
        HostName 192.0.2.1
        User tester
    EOS

    assert_match "tester@192.0.2.1", shell_output("#{bin}/purple --list")
  end
end
