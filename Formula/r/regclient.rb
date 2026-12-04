class Regclient < Formula
  desc "Docker and OCI Registry Client in Go and tooling using those libraries"
  homepage "https://regclient.org/"
  url "https://github.com/regclient/regclient/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "5da3b423ad9f0d2389a6f59ac3c000907317bdc019b7e61fc1e1bacc3b3b25b1"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/regclient/regclient.git", branch: "main"

  bottle do
    manifest_sha256 "c903dc02d62e0ee7ed332f7e5114ef8eb7377c7bd86cce39a70abdbc90804993"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b7498f3882208fdb641f396d718baa38598261c517b490043a2d39fe9cd4f7d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b7498f3882208fdb641f396d718baa38598261c517b490043a2d39fe9cd4f7d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b7498f3882208fdb641f396d718baa38598261c517b490043a2d39fe9cd4f7d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ad6effeab701fe1857fb0bc62615841d74a75c6c5d2d57db1a189aa639b4df92"
    sha256 cellar: :any,                 x86_64_linux:      "3b1410e7d248d5de6829cc8491bd97cf3e5595ac4f6287c8d337476ed91e4bf9"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/regclient/regclient/internal/version.vcsTag=#{version}"
    ["regbot", "regctl", "regsync"].each do |f|
      system "go", "build", *std_go_args(ldflags:, output: bin/f), "./cmd/#{f}"

      generate_completions_from_executable(bin/f, shell_parameter_format: :cobra)
    end
  end

  test do
    output = shell_output("#{bin}/regctl image manifest docker.io/library/alpine:latest")
    assert_match "docker.io/library/alpine:latest", output

    assert_match version.to_s, shell_output("#{bin}/regbot version")
    assert_match version.to_s, shell_output("#{bin}/regctl version")
    assert_match version.to_s, shell_output("#{bin}/regsync version")
  end
end
