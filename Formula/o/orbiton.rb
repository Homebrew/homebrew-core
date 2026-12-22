class Orbiton < Formula
  desc "Fast and config-free text editor and IDE limited by VT100"
  homepage "https://roboticoverlords.org/orbiton/"
  url "https://github.com/xyproto/orbiton/archive/refs/tags/v2.75.1.tar.gz"
  sha256 "f433ccdce67e5e563cd4d5d55748a0df982eaf506e76ba8bb90cf10c93615f76"
  license "BSD-3-Clause"
  head "https://github.com/xyproto/orbiton.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ea9dcf8728aa75ac9914fea4838b10b941f0e2a519e4c0bfbfa05ed36192cacd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7515058975c0a907ae8d42e009343209b95455e915de63d83d19d809dc61a0a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7515058975c0a907ae8d42e009343209b95455e915de63d83d19d809dc61a0a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7515058975c0a907ae8d42e009343209b95455e915de63d83d19d809dc61a0a6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea58e3952792e72c57c6632c2b9500f82a79cd6b75d67f54aea20c47e2e634a1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "02ac695f9196b5f4021411ec0bae783e39388891306992e61dea2eeb1a2da6c0"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "xorg-server" => :test
    depends_on "xclip"
  end

  deny_network_access!

  def install
    system "make", "install", "symlinks", "license", "DESTDIR=", "PREFIX=#{prefix}", "MANDIR=#{man}"
  end

  test do
    (testpath/"hello.txt").write "hello\n"
    copy_command = "#{bin}/o --copy #{testpath}/hello.txt"
    paste_command = "#{bin}/o --paste #{testpath}/hello2.txt"

    if OS.linux?
      system "xvfb-run", "sh", "-c", "#{copy_command} && #{paste_command}"
      assert_equal (testpath/"hello.txt").read, (testpath/"hello2.txt").read
    else
      # `--copy` and `--paste` need the pasteboard, which the test sandbox blocks
      assert_match "hello", shell_output("#{bin}/o --list #{testpath}/hello.txt")
    end
  end
end
