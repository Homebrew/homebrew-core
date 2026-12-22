class Kwctl < Formula
  desc "CLI tool for the Kubewarden policy engine for Kubernetes"
  homepage "https://www.kubewarden.io/"
  url "https://github.com/kubewarden/adm-controller/archive/refs/tags/v1.40.0.tar.gz"
  sha256 "daed71834c096640d44510016ae700d9a58362f4b6fbd7cc6db237ccd3219954"
  license "Apache-2.0"
  head "https://github.com/kubewarden/adm-controller.git", branch: "main"

  bottle do
    manifest_sha256 "6afed851dc33cd3718a1fd92624b85422f3862f90c779a2cf939a700ec61b5d5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e44b25769cf8e90b3c948e34d414d66320504ace86aff65c4c60a42f0bb9c7f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d54a37f9d85b5393c4fc88daf715363721d2f7c7cfb3187947fee64440a673ad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8906293a7ae43c99cf533b763b9a8c1ad7a026a18375b9fca367f286e1d35959"
    sha256 cellar: :any,                 arm64_linux:       "c693763f90cbb1afd2420f83a53d987fde4e56a10eedcb62f6f02b45808c452f"
    sha256 cellar: :any,                 x86_64_linux:      "1b7e5ce5564b3c9043e9e58a995e27a87fc8ccb27f83fc8540fd574ffdac9e56"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  # The test downloads a policy from the container registry.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/kwctl")

    generate_completions_from_executable(bin/"kwctl", "completions", "--shell")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kwctl --version")

    test_policy = "ghcr.io/kubewarden/policies/safe-labels:v0.1.7"
    system bin/"kwctl", "pull", test_policy
    assert_match test_policy, shell_output("#{bin}/kwctl policies")

    (testpath/"ingress.json").write <<~JSON
      {
        "uid": "1299d386-525b-4032-98ae-1949f69f9cfc",
        "kind": {
          "group": "networking.k8s.io",
          "kind": "Ingress",
          "version": "v1"
        },
        "resource": {
          "group": "networking.k8s.io",
          "version": "v1",
          "resource": "ingresses"
        },
        "name": "foobar",
        "operation": "CREATE",
        "userInfo": {
          "username": "kubernetes-admin",
          "groups": [
            "system:masters",
            "system:authenticated"
          ]
        },
        "object": {
          "apiVersion": "networking.k8s.io/v1",
          "kind": "Ingress",
          "metadata": {
            "name": "tls-example-ingress",
            "labels": {
              "owner": "team"
            }
          },
          "spec": {
          }
        }
      }
    JSON
    (testpath/"policy-settings.json").write <<~JSON
      {
        "denied_labels": [
          "owner"
        ]
      }
    JSON

    output = shell_output(
      "#{bin}/kwctl run " \
      "registry://#{test_policy} " \
      "--request-path #{testpath}/ingress.json " \
      "--settings-path #{testpath}/policy-settings.json",
    )
    assert_match "The following labels are denied: owner", output
  end
end
