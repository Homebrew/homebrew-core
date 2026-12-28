class Mawk < Formula
  desc "Interpreter for the AWK Programming Language"
  homepage "https://invisible-island.net/mawk/"
  url "https://invisible-mirror.net/archives/mawk/mawk-1.3.4-20261228.tgz"
  sha256 "3108166074ea57b12e9534b51630cb69783d1c86980c0fe9dea95bf9c779365f"
  license "GPL-2.0-only"

  livecheck do
    url "https://invisible-mirror.net/archives/mawk/?C=M&O=D"
    regex(/href=.*?mawk[._-]v?(\d+(?:\.\d+)+(?:-\d+)?)\.t/i)
  end

  bottle do
    manifest_sha256 "6b17cc3490dd83db9a66c638a341ef1520ed9483b01ef996c9bc616755577719"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc998d1b9074c47b3479570a18406c6277a296cca2f3bc59291e90d79025cc2a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ff28956c474df56a82581f15192668fb13afc72fe47345de7678402bd5b46a9d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d894da550dde8a92848451ce33cc4e44c933c36a9f75e5a04c2cb54de472dbe3"
    sha256 cellar: :any,                 arm64_linux:       "5c7e73effd0fb5e8a5016eedde495c50529475000a185a64c6eb90f34cf73398"
    sha256 cellar: :any,                 x86_64_linux:      "3be4fe0a8d169dce4c9aa4902745d2ed0a2f4647aae216ab67a23ae88423dfc4"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-debug",
                          "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--disable-silent-rules",
                          "--with-readline=/usr/lib",
                          "--mandir=#{man}"
    system "make", "install"
  end

  test do
    mawk_expr = '/^mawk / {printf("%s-%s", $2, $3)}'
    ver_out = pipe_output("#{bin}/mawk '#{mawk_expr}'", shell_output("#{bin}/mawk -W version 2>&1"))
    assert_equal version.to_s, ver_out
  end
end
