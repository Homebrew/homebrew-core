class Exiftags < Formula
  desc "Utility to read EXIF tags from a digital camera JPEG file"
  homepage "https://johnst.org/sw/exiftags/"
  url "https://johnst.org/sw/exiftags/exiftags-1.02.tar.gz"
  sha256 "4c6c7d7fc059686013cc555b251dd5ae2733c37efa16a601b0ea26ce177e1b7a"
  license "BSD-4-Clause"

  livecheck do
    url :homepage
    regex(/href=.*?exiftags[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ff6dbeea7a68a7b936c2e460ee855468242a07d4b364afb1b6ea6183cfcb6bdf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f01afee08915e30637d1b1db1d4d4f4c010dc80a2189bcbf3a748bbaea1fb681"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f876a3af4b9fedf7626909c04469d731e3f39c0d59fb4ac1c984ab6ac0793ac3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ef521a4a8fb6e1704c9f69d14aa7dff8b85c3187ec4beabd883135df9cdef72b"
    sha256 cellar: :any,                 arm64_linux:       "0839a5118c9cfe42ff47bc4584980cb5496866a943ec28b46b48aaf6109fdecc"
    sha256 cellar: :any,                 x86_64_linux:      "efb2e735887ec1611888f914f78fdcd1daed9792196e4eeaa0ad57a8acc2d01b"
  end

  deny_network_access!

  def install
    bin.mkpath
    man1.mkpath
    system "make", "prefix=#{prefix}", "mandir=#{man}", "install"
  end

  test do
    test_image = test_fixtures("test.jpg")
    assert_match "couldn't find Exif data",
                 shell_output("#{bin}/exiftags #{test_image} 2>&1", 1)
  end
end
