class Bastet < Formula
  desc "Bastard Tetris"
  homepage "https://fph.altervista.org/prog/bastet.html"
  url "https://github.com/fph/bastet/archive/refs/tags/0.43.2.tar.gz"
  sha256 "f219510afc1d83e4651fbffd5921b1e0b926d5311da4f8fa7df103dc7f2c403f"
  license "GPL-3.0-or-later"
  revision 15

  bottle do
    manifest_sha256 "899e7e4a8c239e77a428f279d8b7cc660f45fb46da732cafcd4137871f0b077b"
    sha256 arm64_golden_gate: "88612357ae703d0c9c4a1b2aae9fe103b1152a770426b85d10c252e90b005e13"
    sha256 arm64_tahoe:       "d8d7f2394ee3c35fb31953158060e9f8634c35b8b5a5af037ea2a11284cf8516"
    sha256 arm64_sequoia:     "919e83d5b5bdd08d7384e55ac3effcfa1dfa721f74b70f91a8bfb23bf568de0d"
    sha256 arm64_linux:       "84f7fb28b276054c0df93fabf62cf791bde2bd3cde43465bd1a1d15f1fc90d77"
    sha256 x86_64_linux:      "ab0c7c1243fb4aac2c2d81a482df04907d113a1179f1bc5dc95d0e56de1aac43"
  end

  depends_on "boost"
  uses_from_macos "ncurses"

  # Fix compilation with Boost >= 1.65, remove for next release
  patch do
    url "https://github.com/fph/bastet/commit/0e03f8d4d6bc6949cf1c447e632ce0d1b98c4be1.patch?full_index=1"
    sha256 "9b937d070a4faf150f60f82ace790c7a1119cff0685b52edf579740d2c415d7b"
    type :backport
    resolves "https://github.com/fph/bastet/issues/6"
  end

  deny_network_access!

  def install
    inreplace %w[Config.cpp bastet.6], "/var", var

    ENV.append "CXX", "-std=c++14"

    system "make", "all"

    # this must exist for games to be saved globally
    (var/"games").mkpath
    touch "#{var}/games/bastet.scores2"

    bin.install "bastet"
    man6.install "bastet.6"
  end

  test do
    with_test_process(bin/"bastet") do
      sleep 3
      assert_path_exists bin/"bastet"
      assert_predicate bin/"bastet", :executable?
    end
  end
end
