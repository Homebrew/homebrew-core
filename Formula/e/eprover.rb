class Eprover < Formula
  desc "Theorem prover for full first-order logic with equality"
  homepage "https://eprover.org/"
  url "https://wwwlehre.dhbw-stuttgart.de/~sschulz/WORK/E_DOWNLOAD/V_3.5/E.tgz"
  version "3.5.16"
  sha256 "d0d0e36716745236ebb0d5f604e18e26b6400b97046ff10c9270299811fd7515"
  license any_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]

  # The tarball in each `V_*` minor version directory is replaced by every patch release
  livecheck do
    url "https://wwwlehre.dhbw-stuttgart.de/~sschulz/E/Download.html"
    regex(/\(E v?(\d+(?:\.\d+)+)\) is the latest release/i)
  end

  bottle do
    manifest_sha256 "ef1e16a8d2dc5b2428527291ae6129e4e0b7760414c96b80acad1803d498ed36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e286f0aab800e62a44901a7dc6aa5f52663ca78236ab80e6945d7dbfba9c922"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7662b1a9f34946e9f6d9f61453b1279ff102a2652a7b250b963a674f6fa9afea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3fac67bf2fd3781d5e50bf2565fac9314f3fb3e30ccb6fe378c7dbb3046c1979"
    sha256 cellar: :any,                 arm64_linux:       "849baba512b3b762659866c8ad617a35a7fb787dc315232a4f1d068f73403815"
    sha256 cellar: :any,                 x86_64_linux:      "14ea88b91bfa13226d61171d26e85c3dc9f48503772c204800d835ec7e964331"
  end

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}",
                          "--man-prefix=#{man1}"
    system "make"
    system "make", "install"
  end

  test do
    system bin/"eprover", "--help"
  end
end
