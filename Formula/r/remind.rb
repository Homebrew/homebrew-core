class Remind < Formula
  desc "Sophisticated calendar and alarm"
  homepage "https://dianne.skoll.ca/projects/remind/"
  url "https://dianne.skoll.ca/projects/remind/download/remind-06.03.10.tar.gz"
  sha256 "92378bb7cf6bf3fbcadb619ba34393ebb5b8f9bc71f804384db88a026a8ebc0d"
  license "GPL-2.0-only"
  head "https://git.skoll.ca/Skollsoft-Public/Remind.git", branch: "master"

  livecheck do
    url :homepage
    regex(%r{href=.*?/download/remind-(\d+(?:[._]\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "0bd1543b166f231c45637f4194c1b61342ca9973185f1418094f7aaeef49fce2"
    sha256 arm64_golden_gate: "c096a526a62e36e4b0b6f0524dd7033db2e613c0159dd50f130bdd6b34212d39"
    sha256 arm64_tahoe:       "c73e87dd1990ef6dcc08fd8b8b0d212077442c0853210782583169a741b09e45"
    sha256 arm64_sequoia:     "c9628c16aa508179cf0064add259480b71c39e5dd9acc1df0535defd3b123c11"
    sha256 arm64_linux:       "6131b7daeabe0df683ad780a07fafbdd643624f0c7db3236a7a8150acdff52d2"
    sha256 x86_64_linux:      "a72ac7f918d0d6498b146333a9d2cf3de4e17c18854c411079173d99f2f40c91"
  end

  conflicts_with "rem", because: "both install `rem` binaries"

  deny_network_access!

  def install
    # Exclude unrecognized options
    args = std_configure_args.reject { |s| s["--disable-debug"] || s["--disable-dependency-tracking"] }

    system "./configure", *args
    system "make", "-C", "src", "install"
    system "make", "-C", "rem2html", "install"
  end

  test do
    (testpath/"reminders.rem").write <<~REM
      SET $OnceFile "./once.timestamp"
      REM ONCE 2015-01-01 MSG Homebrew Test
    REM
    assert_equal "Reminders for Thursday, 1st January, 2015:\n\nHomebrew Test\n\n",
      shell_output("#{bin}/remind reminders.rem 2015-01-01")
  end
end
