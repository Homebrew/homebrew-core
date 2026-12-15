class Nrg2iso < Formula
  desc "Extract ISO9660 data from Nero nrg files"
  homepage "http://gregory.kokanosky.free.fr/v4/linux/nrg2iso.en.html"
  url "https://distfiles.macports.org/nrg2iso/nrg2iso-0.4.1.tar.gz"
  mirror "http://gregory.kokanosky.free.fr/v4/linux/nrg2iso-0.4.1.tar.gz"
  sha256 "3be36a416758fc1910473b49a8dadf2a2aa3d51f1976197336bc174bc1e306e5"
  license "GPL-3.0-or-later"

  # The latest version reported on the English page (nrg2iso.en.html) and the
  # main French page (nrg2iso.html) can differ, so we may want to keep an eye
  # on this to make sure we don't miss any versions.
  livecheck do
    url :homepage
    regex(/href=.*?nrg2iso[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "792b5dbc8b4dcd9fc7450ae721631d7a95d10980b85700d5202faaa38f7cc433"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "baaf4ed1ad157ca22edadaf78745129dad4b61cfd7d2578a6560722aed838d82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e3e40609655a903bf15b7b74cca8dd7e74be5e79b1d363cc838672d60d6b4b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2f1d58f67f14d00b757723122fa33b637eee7d39ee468f900d49776d423f49c2"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "c09a924e840e8dc516e7164e678386d07de4f6b28d73aff61cc8242cdb0f99ef"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "99f68337a5c1aef14aff2ae516a4a87c1e51c886c1485c6a8b5e5abf5a0253f4"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "2f66686ff7f33af0e071175ff79b600cd843a1e8daeb94af0785844a56528a9f"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "ca8279b0cbdf542068fad1c72abbd63dab1c756a315e676a0e704d19196feeb9"
    sha256 cellar: :any_skip_relocation, sonoma:            "d9a8a236b5cec92e5fe801e39c8a8d35e1578887690d21fb81947a731c403b88"
    sha256 cellar: :any_skip_relocation, ventura:           "b58424cd717ffc269c6a5208922f5a91375040c4e2d2a53e280645d0547a3e71"
    sha256 cellar: :any_skip_relocation, monterey:          "1de954133ee56482c496ff5fa1d688048a3487a08aee8c4c9a47b733631a135a"
    sha256 cellar: :any_skip_relocation, big_sur:           "fad5cff7cbfe394a08dbe9f52f0f0d7872be02fde704cd610bb2cafba844fae6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "516d3243088cdfed8f020ec6aa7a5684b18006c9bbf34d70bc52ac2a8fbbb025"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "740b102a8a4df8a8523a8b7812e3eed07f9ce6e0e1c8557867360fe4c1a18136"
  end

  deny_network_access!

  def install
    # fix version output issue
    inreplace "nrg2iso.c", "VERSION \"0.4\"", "VERSION \"#{version}\""

    system "make"
    bin.install "nrg2iso"
  end

  test do
    assert_equal "nrg2iso v#{version}",
      shell_output("#{bin}/nrg2iso --version").chomp
  end
end
