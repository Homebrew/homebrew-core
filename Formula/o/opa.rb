class Opa < Formula
  desc "Open source, general-purpose policy engine"
  homepage "https://www.openpolicyagent.org"
  url "https://github.com/open-policy-agent/opa/archive/refs/tags/v1.23.1.tar.gz"
  sha256 "394d53cc3f9a533c2f54a885830f9092b284e7d2e3fff634dc255b6fb0d9d3d7"
  license "Apache-2.0"
  head "https://github.com/open-policy-agent/opa.git", branch: "main"

  bottle do
    manifest_sha256 "74dde0ae58976aec8cb15f0e99e8bc2466e436d2fe3ddafc039499b82e4dc871"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ea85d7078af475e641a7dc7003a602f7b126f30849f76766e8c92e5cdd19231c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "207d2c37b58348ba2d2cac0b7c3101241fafd4617f17651019561a1d2ba57df9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ee1ddb158d703c690ff12b27dfbf2c0d185ff1b54a51853957d6d00ee8ce5e05"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e337c5e845b98d2ebceed0b3a5fcff6f135cab1d48a1354540f1e9083f772d7"
    sha256 cellar: :any,                 x86_64_linux:      "a812ff4f431bbac00e2ec707917230f262773f8cd074802f88873bab06cad26d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/open-policy-agent/opa/version.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
    system "./build/gen-man.sh", "man1"
    man.install "man1"

    generate_completions_from_executable(bin/"opa", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/opa eval -f pretty '[x, 2] = [1, y]' 2>&1")
    assert_equal "┌───┬───┐\n│ x │ y │\n├───┼───┤\n│ 1 │ 2 │\n└───┴───┘\n", output
    assert_match "Version: #{version}", shell_output("#{bin}/opa version 2>&1")
  end
end
