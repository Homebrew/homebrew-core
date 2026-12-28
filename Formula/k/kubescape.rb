class Kubescape < Formula
  desc "Kubernetes testing according to Hardening Guidance by NSA and CISA"
  homepage "https://kubescape.io"
  # Use GitHub repo URL because the version for the build will be automatically fetched from git.
  url "https://github.com/kubescape/kubescape.git",
      tag:      "v4.0.23",
      revision: "343cf6ad466cadaa1b004f7327feb90c3107c7ee"
  license "Apache-2.0"
  head "https://github.com/kubescape/kubescape.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "de61bc98398adfa76c17a4a84e3fc70273c9a61d7748e22000461459a0eba521"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23a180610b63a469ec31844d1686983cba1e74c018a37c18cdad912d5e56d07e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f7053d8ee6ee18911ccd250d1b591ce47a19964e62535b5987e737c5c1b38010"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e08da5eb071a1b2a12c6bd28c014f40ed834ae7d7b48ca330262f71a8f1199c9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "142fcf71036dc0b6b2732b8896afc0793e056b38dad440b7a8a1ab0c06679994"
    sha256 cellar: :any,                 x86_64_linux:      "7c853d2364a3657996ca460e9659d32036d411c0ca061f461a29966a800f94ad"
  end

  depends_on "go" => :build

  # `test do` block downloads framework artifacts and scans a remote URL
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"kubescape", shell_parameter_format: :cobra)
  end

  test do
    manifest = "https://raw.githubusercontent.com/GoogleCloudPlatform/microservices-demo/main/release/kubernetes-manifests.yaml"
    assert_match "Failed resources by severity:", shell_output("#{bin}/kubescape scan framework nsa #{manifest}")

    assert_match version.to_s, shell_output("#{bin}/kubescape version")
  end
end
