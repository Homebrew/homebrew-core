class Gptfdisk < Formula
  desc "Text-mode partitioning tools"
  homepage "https://www.rodsbooks.com/gdisk/"
  url "https://downloads.sourceforge.net/project/gptfdisk/gptfdisk/1.0.10/gptfdisk-1.0.10.tar.gz"
  sha256 "2abed61bc6d2b9ec498973c0440b8b804b7a72d7144069b5a9209b2ad693a282"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "c823fa88aecc9133a58a723340fcd997046ba8cd0e14fb168cbde902fda0cb34"
    sha256 cellar: :any, arm64_golden_gate: "5ffa75e534a068bbc63dc89b0759bec33c8b77e93106c3fb54ea2cbde08b501c"
    sha256 cellar: :any, arm64_tahoe:       "482b0f0fe709a84285eb99e2362bfc9720a4dc399ba7ab287ddf1468adcd652a"
    sha256 cellar: :any, arm64_sequoia:     "23abcb83a43d503ebad6cf67f8dee24b164411b27abf0a08dd2198d935466412"
    sha256 cellar: :any, arm64_linux:       "4c5425a5b0f8b1069c0d0a99d599ca31cf057e6b84deaeb764b0710c7382fcd2"
    sha256 cellar: :any, x86_64_linux:      "1763524b3d1d50ebf3808c09d8d319ead73099a28d1ea79a32d2812dd9e1c7dd"
  end

  depends_on "popt"

  uses_from_macos "ncurses"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    if OS.mac?
      inreplace "Makefile.mac" do |s|
        s.gsub! "/usr/local/Cellar/ncurses/6.2/lib/libncurses.dylib", "-L/usr/lib -lncurses"
        s.gsub! "-L/usr/local/lib $(LDLIBS) -lpopt", "-L#{formula_opt_lib("popt")} $(LDLIBS) -lpopt"
      end

      system "make", "-f", "Makefile.mac"
    else
      system "make", "-f", "Makefile"
    end

    %w[cgdisk fixparts gdisk sgdisk].each do |program|
      bin.install program
      man8.install "#{program}.8"
    end
  end

  test do
    system "dd", "if=/dev/zero", "of=test.dmg", "bs=1024k", "count=1"
    assert_match "completed successfully", shell_output("#{bin}/sgdisk -o test.dmg")
    assert_match "GUID", shell_output("#{bin}/sgdisk -p test.dmg")
    assert_match "Found valid GPT with protective MBR", shell_output("#{bin}/gdisk -l test.dmg")
  end
end
