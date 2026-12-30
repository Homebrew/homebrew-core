class RiemannClient < Formula
  desc "C client library for the Riemann monitoring system"
  homepage "https://git.madhouse-project.org/algernon/riemann-c-client"
  # Using git checkout to avoid Forgejo upgrades impacting git archive tarballs.
  url "https://git.madhouse-project.org/algernon/riemann-c-client.git",
      tag:      "riemann-c-client-2.2.3",
      revision: "623eba154c09da2149eeb5ffbfa8b4eda49249f0"
  license "EUPL-1.2"
  compatibility_version 1
  head "https://git.madhouse-project.org/algernon/riemann-c-client.git", branch: "main"

  bottle do
    manifest_sha256 "5a238cbdcabab38dd39205f66a1c149e3a525f369db620991cf371743bdd75da"
    sha256 cellar: :any, arm64_golden_gate: "2277e064c5e386986e88f205a2386caa54675062dfdabeeda279706986c05dd5"
    sha256 cellar: :any, arm64_tahoe:       "9ca49a121685709aa1aac32430bb3f645b2835d8a6012d8d5a5de2173c30765b"
    sha256 cellar: :any, arm64_sequoia:     "60b9b9feca0dfe9a69fa56b7cb5562ceff144ca37e6af984f6ef063c41486e26"
    sha256 cellar: :any, arm64_linux:       "6e1e0e50845f5dc013be056febd9b6b25b4e79a3b71d503264fe5900c8c7f9f6"
    sha256 cellar: :any, x86_64_linux:      "e274e392aa708cf4c85a98e6d2b96adc72225068663683a32619ff679f2972d6"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "json-c"
  depends_on "openssl@4"
  depends_on "protobuf-c"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--with-tls=openssl", *std_configure_args
    system "make"
    system "make", "check"
    system "make", "install"
  end

  test do
    system bin/"riemann-client", "send", "-h"
  end
end
