class Jpegoptim < Formula
  desc "Utility to optimize JPEG files"
  homepage "https://github.com/tjko/jpegoptim"
  url "https://github.com/tjko/jpegoptim/releases/download/v1.5.7/jpegoptim-1.5.7.zip"
  sha256 "f64fabd10137999fb57478c71dd315b589fef1b4f2e4c42eefab81ddf464a826"
  license "GPL-3.0-or-later"
  head "https://github.com/tjko/jpegoptim.git", branch: "main"

  bottle do
    manifest_sha256 "1953d19cc6af33dc3f2d1ccf60ef3fe00a657205962681d59255fecdb0c0ddfe"
    sha256 cellar: :any, arm64_golden_gate: "b672ed026be917b801a07f75bda31197476a6e1997001ebc29c99ccfba6ae3ed"
    sha256 cellar: :any, arm64_tahoe:       "ae1f3a7653a6133cfd7a1c50d1a94a2d064730a106b223151bbeb36698916710"
    sha256 cellar: :any, arm64_sequoia:     "8e3d951cb3c8a98caa0b0a096296a7e5ebc9196921245e24d773857e687fecbe"
    sha256 cellar: :any, arm64_linux:       "0b8446a9ad32a8cd78f7bb420b2da068e07ec1af12c1deb677c212f7b15219b6"
    sha256 cellar: :any, x86_64_linux:      "814eba7f0325e6dcf82c06b02395d94f47b76b6557f4cce7a679c37d6f1087e7"
  end

  depends_on "jpeg-turbo"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    ENV.deparallelize # Install is not parallel-safe
    system "make", "install"
  end

  test do
    source = test_fixtures("test.jpg")
    assert_match "OK", shell_output("#{bin}/jpegoptim --noaction #{source}")
  end
end
