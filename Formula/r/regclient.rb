class Regclient < Formula
  desc "Docker and OCI Registry Client in Go and tooling using those libraries"
  homepage "https://regclient.org/"
  url "https://github.com/regclient/regclient/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "5c3e02387dd6131d4a75d76dd2d8d363cf94f5672cbfc9af68f4d7f572599b4b"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/regclient/regclient.git", branch: "main"

  bottle do
    manifest_sha256 "43da43c39947f8f0f7def91a9ebb3cd19c138c927737364d15a0c3e1029e75ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5512fc246e9acf5653563d9f54c3cf06c7241a8d92db6ed20f87446948153354"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5512fc246e9acf5653563d9f54c3cf06c7241a8d92db6ed20f87446948153354"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5512fc246e9acf5653563d9f54c3cf06c7241a8d92db6ed20f87446948153354"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c3af53a596fb501e8d46618adc864d1a0e6380bb8a8ee2a97a09b85b82416913"
    sha256 cellar: :any,                 x86_64_linux:      "3e436bbece45ded69d98bbd39ca05e751bcd0c9a0d83b6713d356585b592d45f"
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
