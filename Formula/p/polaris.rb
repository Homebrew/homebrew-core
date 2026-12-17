class Polaris < Formula
  desc "Validation of best practices in your Kubernetes clusters"
  homepage "https://www.fairwinds.com/polaris"
  url "https://github.com/FairwindsOps/polaris/archive/refs/tags/v10.2.9.tar.gz"
  sha256 "63568e58cc5aff9dd8fc731f0b1f856454f3be03079dceaafa3a55d617db2f3e"
  license "Apache-2.0"
  head "https://github.com/FairwindsOps/polaris.git", branch: "master"

  bottle do
    manifest_sha256 "6dc493a51462b1183757dc159d3af7713fb63dc0a55a741b1320e76bc7bbbb72"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1b6dab8647cb23fa18c72b8f24154f21eb44cfef737de661e063edc4cb25963"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c5880a14bfa4eabd306daf832e24fabc31666c5b6594784b30d9f12bcf3aaf8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c25c84ff57d714f04a603c10e4c2335149aee1a8de265f86e4e5d33353996595"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b429159b7c2e98db7191c9379acb36580159e4b2f7269328d4fa88205d20518f"
    sha256 cellar: :any,                 x86_64_linux:      "b60ca407c5e8a9b787ef2df39f9fefd488c3bd9a6182c4d36af9922c2a170e5d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version} -X main.Commit=#{tap.user}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"polaris", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/polaris version")

    (testpath/"deployment.yaml").write <<~YAML
      apiVersion: apps/v1
      kind: Deployment
      metadata:
        name: nginx
      spec:
        replicas: 1
        selector:
          matchLabels:
            app: nginx
        template:
          metadata:
            labels:
              app: nginx
          spec:
            containers:
            - name: nginx
              image: nginx:1.14.2
              resources: {}
    YAML

    output = shell_output("#{bin}/polaris audit --format=json #{testpath}/deployment.yaml 2>&1", 1)
    assert_match "try setting KUBERNETES_MASTER environment variable", output
  end
end
