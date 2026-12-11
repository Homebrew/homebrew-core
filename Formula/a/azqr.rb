class Azqr < Formula
  desc "Azure Quick Review"
  homepage "https://azure.github.io/azqr/"
  # pull from git tag to get submodules
  url "https://github.com/Azure/azqr.git",
      tag:      "v.4.3.3",
      revision: "3871f9344306ead037e728a491e4d33682545347"
  license "MIT"
  head "https://github.com/Azure/azqr.git", branch: "main"

  bottle do
    manifest_sha256 "c97ebe35520cc4fc56a73997076b3fe269a7028070069be657acf5f1d935d1ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7774cb666fd8bef8b6b45e6f539cd491ad5b149ce4b61f650e1bf56df7e29603"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7774cb666fd8bef8b6b45e6f539cd491ad5b149ce4b61f650e1bf56df7e29603"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7774cb666fd8bef8b6b45e6f539cd491ad5b149ce4b61f650e1bf56df7e29603"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "193d92ee1c28b2e0cf5a1669581af2b8d8a2e4a3519b6ac85d01d74b79cf25df"
    sha256 cellar: :any,                 x86_64_linux:      "2906cc60c6a1a9b8c4c324b48f9ba330368904ffb30399c66d8746ee2cf3ab03"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/Azure/azqr/cmd/azqr/commands.version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/azqr"

    generate_completions_from_executable(bin/"azqr", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/azqr -v")
    output = shell_output("#{bin}/azqr scan --filters notexists.yaml 2>&1", 1)
    assert_includes output, "failed reading data from file"
    output = shell_output("#{bin}/azqr scan 2>&1", 1)
    assert_includes output, "Failed to list subscriptions"
  end
end
