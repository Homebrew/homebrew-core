class Opa < Formula
  desc "Open source, general-purpose policy engine"
  homepage "https://www.openpolicyagent.org"
  url "https://github.com/open-policy-agent/opa/archive/refs/tags/v1.23.2.tar.gz"
  sha256 "6fe0c57e423a0b1ab01c2137de34aadf4615e06132d45d2eddf78b3c348e5321"
  license "Apache-2.0"
  head "https://github.com/open-policy-agent/opa.git", branch: "main"

  bottle do
    manifest_sha256 "ad28bc2582f4ce88122231edf32c887dd2732011b555f105d5f95b74dec11c6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18a5bdafafa91daafaf8cdb2441eef93a28bde20faac82378b148c054906bed9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "59e3dbd39495bba4d8728ae98f7b70a9c5cae2a415ad6884fc57a3ceec765eec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a926ede753a9aaf701de939a1bda4928c8ec8450eeaf875637921fc36cdd0be7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1eb58e0e7781b4e96fd88234f856b85e12e78fbc6ae234d55e249940c6d381e6"
    sha256 cellar: :any,                 x86_64_linux:      "4cfa35a2985f49d39c7c081d34575fb226e4813aee15574e2412693e2a1367ca"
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
