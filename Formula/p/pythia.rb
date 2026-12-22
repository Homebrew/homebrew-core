class Pythia < Formula
  desc "Monte Carlo event generator"
  homepage "https://pythia.org"
  url "https://pythia8.web.cern.ch/releases/pythia83/pythia8319.tgz"
  version "8.319"
  sha256 "3e5fa8f71d423210de62f6c308a00080fa3a710e5f5dc2f6807294bacff3b04d"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://pythia.org/releases"
    regex(/href=.*?pythia(\d)(\d{3})\.t/i)
    strategy :page_match do |page, regex|
      page.scan(regex).map { |match| match.join(".") }
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "693948bef30826a48efa9b0055a201637ee4dba47f21e19bc09c96763a25d29c"
    sha256 arm64_golden_gate: "a8e75e27f511671416c58ee922aac2d882214767bda50a7b47bb713a3ec0e7dd"
    sha256 arm64_tahoe:       "9050c37f189498b941cb3accd3f09807e448d310bd287afad6342dd80789e2c0"
    sha256 arm64_sequoia:     "2d8dbe871c3acd8f44bdce38b77ca9fd80a6e113bb7408a2bc4c63cb84c1d379"
    sha256 arm64_linux:       "525f602e989d350b14c851d7c77413c3b34f58595344b4898ef3bb4cdfea1b8c"
    sha256 x86_64_linux:      "a62f1fb05e7e9a7af9280eb76a48a37dffe136a9ee4e69d7565ca9b4850cae90"
  end

  uses_from_macos "rsync" => :build

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include "Pythia8/Pythia.h"

      int main() {
        Pythia8::Pythia pythia;
        return pythia.settings.mode("Beams:idA") == 2212 ? 0 : 1;
      }
    CPP

    flags = shell_output("#{bin}/pythia8-config --cxxflags --libs").split
    system ENV.cxx, "test.cc", "-o", "test", *flags
    system "./test"
  end
end
