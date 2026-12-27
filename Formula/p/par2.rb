class Par2 < Formula
  desc "Parchive: Parity Archive Volume Set for data recovery"
  homepage "https://parchive.github.io"
  url "https://github.com/Parchive/par2cmdline/releases/download/v2.1.0/par2cmdline-2.1.0.tar.bz2"
  sha256 "da77176599501ab889d9609488872e51e998634186803212679eb6c6b281b360"
  license "GPL-2.0-or-later"
  head "https://github.com/Parchive/par2cmdline.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "56faf315d69d6e870dc37040cdbe5c42a9c96186fa13c8859cbd9791a6000020"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38ed0d1ca3c8e2eedd3e2086706249c003d10e6d49e446f8b8efd264f8a78631"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eeaa9ddf6163782ef28b8614889e7035fe6d059dd1a8ff1b8d62c10d1cd90737"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3088d4a217f8e8ada6fd812e3c407d9cf3f7a44f90ebbc1fe8671848df9a1628"
    sha256 cellar: :any,                 arm64_linux:       "a434051c3b3b8ebc39875e9f677cd285191625294a32f6e9896e5b6f373d6a63"
    sha256 cellar: :any,                 x86_64_linux:      "6eb4ecfea7cd43ab561dc2d2cfa0f69e3a683f750d298f30a006f45cbd5caa9b"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # Protect a file with par2.
    test_file = testpath/"some-file"
    test_file.write "file contents"
    system bin/"par2", "create", test_file

    # "Corrupt" the file by overwriting, then ask par2 to repair it.
    File.write test_file, "corrupted contents"
    repair_command_output = shell_output("#{bin}/par2 repair #{test_file}")

    # Verify that par2 claimed to repair the file.
    assert_match "1 file(s) exist but are damaged.", repair_command_output
    assert_match "Repair complete.", repair_command_output

    # Verify that par2 actually repaired the file.
    assert_equal "file contents", test_file.read
  end
end
