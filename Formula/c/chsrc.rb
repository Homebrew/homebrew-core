class Chsrc < Formula
  desc "Change Source for every software on every platform from the command-line"
  homepage "https://chsrc.run/"
  url "https://github.com/RubyMetric/chsrc/archive/refs/tags/v0.2.8.tar.gz"
  sha256 "cfb5b0d8bbe1699b72f46780b412eed138884309bfbc21811234f6bce7225d62"
  license "GPL-3.0-or-later"
  head "https://github.com/RubyMetric/chsrc.git", branch: "main"

  bottle do
    manifest_sha256 "5635976388039b977a84e9364afb2a3fe87b72d5a4f97bd9fbc8aca0bf256a21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c16b32d7b99492fd1d97989c0623a6c24cbf774870518c649b07fe010c296a45"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19f9dcff23ea7ea4fdbd6b431610bf908e4bf787218e772346bcd24cfee35e26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17dfea40424e0c91a4512c8b294d0086496e0a991ef2afc4a44ab6209156e317"
    sha256 cellar: :any,                 arm64_linux:       "b38b825df26056fb0c81a7521b329968010725aa5a76c60d3d7c26d946a913f2"
    sha256 cellar: :any,                 x86_64_linux:      "89a0ff239bf54ea0bdcaf2c2647c1c460522078bba7a0e16d711c3a65d6dcedd"
  end

  deny_network_access!

  def install
    system "make"
    bin.install "chsrc"
  end

  test do
    assert_match(/mirrorz\s*MirrorZ.*MirrorZ/, shell_output("#{bin}/chsrc list"))
    assert_match version.to_s, shell_output("#{bin}/chsrc --version")
  end
end
