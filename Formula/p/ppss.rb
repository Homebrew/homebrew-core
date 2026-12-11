class Ppss < Formula
  desc "Shell script to execute commands in parallel"
  homepage "https://github.com/louwrentius/PPSS"
  url "https://storage.googleapis.com/google-code-archive-downloads/v2/code.google.com/ppss/ppss-2.97.tgz"
  sha256 "25d819a97d8ca04a27907be4bfcc3151712837ea12a671f1a3c9e58bc025360f"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "5047323efdc5e40ec05e2f360a2ec18d252442391c1741de00336a3014408c60"
    sha256 cellar: :any_skip_relocation, all: "e341e42c45d8ab9d5251b5330405329c45f1342a2cd94a466764b894a2b9ac6c"
  end

  deprecate! date: "2026-07-17", because: :deprecated_upstream
  disable! date: "2027-01-17", because: :deprecated_upstream

  deny_network_access!

  def install
    bin.install "ppss"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ppss --version")
  end
end
