class Rhash < Formula
  desc "Utility for computing and verifying hash sums of files"
  homepage "https://sourceforge.net/projects/rhash/"
  url "https://downloads.sourceforge.net/project/rhash/rhash/1.4.7/rhash-1.4.7-src.tar.gz"
  sha256 "fd0c9a540a542dfbdd3474edc2e15f4f77bc91db778e2581f6a2a80f1f5c82c6"
  license "0BSD"
  compatibility_version 2
  head "https://github.com/rhash/RHash.git", branch: "master"

  bottle do
    manifest_sha256 "4e2af60f4f451c709946cbb43a9498c6ca266e0a7256bfdcfffcd515d215036d"
    sha256 arm64_golden_gate: "b12f85b487249ba467ef6520b778bf5939b32dc54f0b6d917c2522b6c103c070"
    sha256 arm64_tahoe:       "7961ea4d8ddf563e2cef3b7a8640b2220c0fed5ed0a6274117c46deb84cac18e"
    sha256 arm64_sequoia:     "78ed819ec948c6227195d12579496014e25f3b56a8acf4ad10ecb219eeaa24ee"
    sha256 arm64_linux:       "58d370e6dc64f962bf915ee0e6899dd7eac245bc98df547e0ae1395f94953a59"
    sha256 x86_64_linux:      "5eb229a58bb906e0380556e9024096ea47b353f55f7437f2ea06106ddd148c2c"
  end

  deny_network_access!

  def install
    # Exclude unrecognized options
    args = std_configure_args.reject { |s| s["--disable-dependency-tracking"] } + %W[
      --disable-lib-static
      --disable-gettext
      --sysconfdir=#{etc}
    ]

    system "./configure", *args
    system "make"
    # Avoid race during installation.
    ENV.deparallelize { system "make", "install" }
    system "make", "install-lib-headers", "install-pkg-config"
    lib.install_symlink (lib/shared_library("librhash", version.major.to_s).to_s) => shared_library("librhash")
  end

  test do
    (testpath/"test").write("test")
    (testpath/"test.sha1").write("a94a8fe5ccb19ba61c4c0873d391e987982fbbd3 test")
    system bin/"rhash", "-c", "test.sha1"
  end
end
