class Azqr < Formula
  desc "Azure Quick Review"
  homepage "https://azure.github.io/azqr/"
  # pull from git tag to get submodules
  url "https://github.com/Azure/azqr.git",
      tag:      "v.4.4.0",
      revision: "7d82ad28005afc4a50dec443c9f32f74974bd818"
  license "MIT"
  head "https://github.com/Azure/azqr.git", branch: "main"

  bottle do
    manifest_sha256 "9c87a5ffce8c8c624d97953e9007cc8e6ceee0491fe9c86425a1859e403956ed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf81546185f86b130271128bb858431a630b14d082a34f7cc48f46335fcbc9cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf81546185f86b130271128bb858431a630b14d082a34f7cc48f46335fcbc9cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf81546185f86b130271128bb858431a630b14d082a34f7cc48f46335fcbc9cf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "499bb60d5e1999ee0d81d42e1eef6d911ed7f3ca848f12a5feca35e2fa8dd745"
    sha256 cellar: :any,                 x86_64_linux:      "8a3e0e0aee6c68a29483a4f77a2bfc6fe6a1236bbe0143698ae65a1e9b6f18c7"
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
