class PodmanTui < Formula
  desc "Podman Terminal User Interface"
  homepage "https://github.com/containers/podman-tui"
  url "https://github.com/containers/podman-tui/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "4663b2f026f8adccf95fb6ed72562078f86c1f8799322083de06e94f871aa7d2"
  license "Apache-2.0"
  head "https://github.com/containers/podman-tui.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "2b6b12016432da410ccbcec16ba3b15ec4592fa9d2c0acafe4331ac44e696f7c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "28b4b45049a6d58ec2c46130c7bcd9f6ad9277bbdf2f517506295609ad1f9ba4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "28b4b45049a6d58ec2c46130c7bcd9f6ad9277bbdf2f517506295609ad1f9ba4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28b4b45049a6d58ec2c46130c7bcd9f6ad9277bbdf2f517506295609ad1f9ba4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7028ea24dffe15b7f4d11e3a9ae8277c4fbcb25ff0e12f4c06c92c6a2c6092f2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ba9f5a7865d50936091153e1ad060472fe7cd5db40cef510d18ad69bab494c7e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    tags = "exclude_graphdriver_btrfs containers_image_openpgp remote"
    system "go", "build", *std_go_args(tags:)
  end

  test do
    require "pty"
    ENV["TERM"] = "xterm"

    PTY.spawn(bin/"podman-tui") do |r, w, _pid|
      sleep 4
      w.write "\cC"
      begin
        output = r.read
        assert_match "Connection:", output
        assert_match "SYSTEM CONNECTIONS[0]", output
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    end

    assert_match "podman-tui v#{version}", shell_output("#{bin}/podman-tui version")
  end
end
