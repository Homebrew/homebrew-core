class Kapp < Formula
  desc "CLI tool for Kubernetes users to group and manage bulk resources"
  homepage "https://carvel.dev/kapp/"
  url "https://github.com/carvel-dev/kapp/archive/refs/tags/v0.66.3.tar.gz"
  sha256 "f32d4564a3b0c6c52626b86370fcebfc2277b0c30eb3769d98af1ecd72336752"
  license "Apache-2.0"
  head "https://github.com/carvel-dev/kapp.git", branch: "develop"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0c46bcb67a7ceb51dfb781bea11a9c2bb05b987c362f2adf52ac10904c507f6d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0439c05503d8b77854691e52502f28adb834edfdf5ab61fffd43d8b368b79f73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c9759a05defbbfd5984e55241ff351425ff46ec07f6e0b2828a0b4d7a8dcda6e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb8c2e3e742f58ca1e68c3ce17b2975ca11d519caab8db4df95795ea10d712c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "63b67fb9972010c940959ed2c829c5b49eb157b50742602d45b5cd2e00da89e1"
    sha256 cellar: :any,                 x86_64_linux:      "ab37a47487e471fdcc63636b03350202974a8a4b1be1d32dd30b82b34eed015e"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    ldflags = "-X carvel.dev/kapp/pkg/kapp/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/kapp"

    generate_completions_from_executable(bin/"kapp", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kapp version")

    output = shell_output("#{bin}/kapp list 2>&1", 1)
    assert_match "try setting KUBERNETES_MASTER environment variable", output

    output = shell_output("#{bin}/kapp deploy-config")
    assert_match "Copy over all metadata (with resourceVersion, etc.)", output
  end
end
