class Gtree < Formula
  desc "Generate directory trees and directories using Markdown or programmatically"
  homepage "https://ddddddo.github.io/gtree/"
  url "https://github.com/ddddddO/gtree/archive/refs/tags/v1.14.10.tar.gz"
  sha256 "0da78a547d41313a6580bf0c3d36992683eb041e669f6cd848ca015a789f862b"
  license "BSD-2-Clause"
  head "https://github.com/ddddddO/gtree.git", branch: "master"

  bottle do
    manifest_sha256 "5792662ad6cd2fd00ac1482df732dd41fcad1ddbb321aff9365ea4a001328603"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53ff18f5c2d5da5b880e14c6bb95809c18b3ce92cf2854fa495812825a67ce6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf657ac4061ee824d1e261b650ce900b1381b7a8fbab824c7d84eec2876d8a62"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf657ac4061ee824d1e261b650ce900b1381b7a8fbab824c7d84eec2876d8a62"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "bf657ac4061ee824d1e261b650ce900b1381b7a8fbab824c7d84eec2876d8a62"
    sha256 cellar: :any_skip_relocation, sonoma:            "051f88324c026087969ee7411b1887a906c3760dea39ca26dd378e53df69cf24"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2db7280129a5ade6bfa0b1676904bbd38effe03c787c59e552ac899137b8133a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "649344a16805fc4b1ace32624df9e75ffd7e0a7dab33c6495baff1e53d9fe2f1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.Revision=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/gtree"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gtree version")

    assert_match "testdata", shell_output("#{bin}/gtree template")
  end
end
