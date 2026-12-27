class Libopenmpt < Formula
  desc "Software library to decode tracked music files"
  homepage "https://lib.openmpt.org/libopenmpt/"
  url "https://lib.openmpt.org/files/libopenmpt/src/libopenmpt-0.8.11+release.autotools.tar.gz"
  version "0.8.11"
  sha256 "8cb9e1952fa7dc362a31cce97a6c4586de22edf042de427121a8d4919d77e724"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url "https://lib.openmpt.org/files/libopenmpt/src/"
    regex(/href=.*?libopenmpt[._-]v?(\d+(?:\.\d+)+)\+release\.autotools\.t/i)
  end

  bottle do
    manifest_sha256 "e2aff60502387aeaaaec7f18c8f89621899152d6a39b4b556f08fc9a9692d161"
    sha256 cellar: :any, arm64_golden_gate: "e1a49d5ed3c7025aca384834572cc7d8e6a89b0489426a11e065e9415fac34ee"
    sha256 cellar: :any, arm64_tahoe:       "346c980598f5b03d743cb000cb0709d9172dfa0f7e2e6e9f139df030b0c3e908"
    sha256 cellar: :any, arm64_sequoia:     "69766ff8b13b5a0ed764093a233a94c4fe9c5d0a79cdf1b8b088dac8f1d30772"
    sha256 cellar: :any, arm64_linux:       "41542d298ac7f27ef0db87122611c1ec9760fa264646436df488ce878bd830e9"
    sha256 cellar: :any, x86_64_linux:      "14bba2529bef291591b15854f6336f039f69448dddd18257be4176c904262c30"
  end

  depends_on "pkgconf" => :build

  depends_on "flac"
  depends_on "libogg"
  depends_on "libsndfile"
  depends_on "libvorbis"
  depends_on "mpg123"
  depends_on "portaudio"

  on_linux do
    depends_on "pulseaudio"
    depends_on "zlib-ng-compat"
  end

  resource "homebrew-mystique.s3m", :test do
    url "https://api.modarchive.org/downloads.php?moduleid=54144#mystique.s3m"
    sha256 "e9a3a679e1c513e1d661b3093350ae3e35b065530d6ececc0a96e98d3ffffaf4"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    resource("homebrew-mystique.s3m").stage do
      output = shell_output("#{bin}/openmpt123 --probe mystique.s3m")
      assert_match "Success", output
    end
  end
end
