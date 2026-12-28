class Snapraid < Formula
  desc "Backup program for disk arrays"
  homepage "https://www.snapraid.it/"
  url "https://github.com/amadvance/snapraid/releases/download/v15.3/snapraid-15.3.tar.gz"
  sha256 "2844cbfa7838dc9546ce7349820b56b4b17581d38844e899e4799a0f3abb4431"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "1e984de6330d64ea74f2561aed4911ab9e25ef8a2beab683ca26b6efa7257961"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca171a91dfd9fa884008e7effccaa1b84dc48ea9e0146eba917b94220ac241de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acf49f0933c4c725d4ac707ad11aa1d6abf1d252f641a42a780cb384b4c23d48"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "63f28685bdda6c40fe4d141d4a7e977325e7130df4edb87866b08a41740109f4"
    sha256 cellar: :any,                 arm64_linux:       "04532f6326d477cec59322847334f3ff30181ed0c8e491bf331786fcbfbb999f"
    sha256 cellar: :any,                 x86_64_linux:      "b411241692ffcfd45337f5f1cf386b09dbc1b147495a80e1388bdf6fc7806194"
  end

  head do
    url "https://github.com/amadvance/snapraid.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/snapraid --version")
  end
end
