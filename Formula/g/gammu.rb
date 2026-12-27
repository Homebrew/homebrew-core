class Gammu < Formula
  desc "Command-line utility to control a phone"
  homepage "https://wammu.eu/gammu/"
  url "https://github.com/gammu/gammu/releases/download/1.45.3/Gammu-1.45.3.tar.gz"
  sha256 "b5c3122ee0384e4a53d7e0a569a8010737ade3b0815fd6b19a34c514ca693e1b"
  license "GPL-2.0-or-later"
  head "https://github.com/gammu/gammu.git", branch: "master"

  bottle do
    manifest_sha256 "e26ca8d7ee510d55bc8a6fe947539fac3adbf5885f92e285a7f4e88ea4a0a953"
    sha256 arm64_golden_gate: "88f1ceca82c8a4d9099a9328c631d816eda5d2267c7cf1dd1243dc39a62cda1f"
    sha256 arm64_tahoe:       "59b88719656156b856f7f75fc6c98da92739470e8f7c64238f280d3fc8fa6157"
    sha256 arm64_sequoia:     "fb79dc116491e538624dfebe8045faf4cdd20180fbe014aa3cbb9d5233164ad5"
    sha256 arm64_linux:       "12945b5aebc328490ff3e64cd79f0802e41fa6db497100eba79a919616555677"
    sha256 x86_64_linux:      "a62afe62b875fabbf8f480a482f98be63858040b3bb922146315f6c50fdf8a09"
  end

  depends_on "cmake" => :build

  depends_on "glib"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    args = %W[
      -DBASH_COMPLETION_COMPLETIONSDIR=#{bash_completion}
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DWITH_Postgres=OFF
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"gammu", "--help"
  end
end
