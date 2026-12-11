class Swiftformat < Formula
  desc "Formatting tool for reformatting Swift code"
  homepage "https://github.com/nicklockwood/SwiftFormat"
  url "https://github.com/nicklockwood/SwiftFormat/archive/refs/tags/0.64.8.tar.gz"
  sha256 "587b2d2eb33da484bc5d7649f5953bb622528bd3540e1aec84d4c19550617976"
  license "MIT"
  head "https://github.com/nicklockwood/SwiftFormat.git", branch: "develop"

  bottle do
    manifest_sha256 "db1c9a9279d6f0a0870204a0a02d10da5e3308a8b281406460966e56d093a88f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e766a1d97c9071211828db50f5cca39e0e1b786c533561ff79a18bcf6ab68715"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "736a89648f733dfa4d6f631d9d1741e86f2dbf8b5abad0ebc730df61f5f707b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc604cbad6a043f2da667e2b15cebb87b1e939fe6363867b5dcc1d1c33ffdcab"
    sha256 cellar: :any,                 arm64_linux:       "8de5a9a2a252786cfe8b9eb5fd7311e380caff1b95fcf835eca9b64a5c60fe6b"
    sha256 cellar: :any,                 x86_64_linux:      "68920a8abc925c389f1873c6a39759ccff3bd6bbddb7e2c6470869d71fb14163"
  end

  uses_from_macos "swift" => :build

  deny_network_access!

  def install
    system "swift", "build", *std_swift_args
    bin.install ".build/release/swiftformat"
  end

  test do
    (testpath/"potato.swift").write <<~SWIFT
      struct Potato {
        let baked: Bool
      }
    SWIFT
    system bin/"swiftformat", testpath/"potato.swift"
  end
end
