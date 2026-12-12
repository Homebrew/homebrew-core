class Polaris < Formula
  desc "Validation of best practices in your Kubernetes clusters"
  homepage "https://www.fairwinds.com/polaris"
  url "https://github.com/FairwindsOps/polaris/archive/refs/tags/v10.2.8.tar.gz"
  sha256 "e347e6d85602439c9468ba23abb4d11269abed33449e4001037935ad97b943da"
  license "Apache-2.0"
  head "https://github.com/FairwindsOps/polaris.git", branch: "master"

  bottle do
    manifest_sha256 "3ec6de218f4e6dc19d8c214aaf080c2d08af7ab7c9112e1c9ba9b1bb9c6dc800"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b2bdc23aa7a864af0066ba57fbc09ae8f552e0b57d11a65ce21951d7e17a969"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4de59bfbcbb3851bc204fe6fdf0c84109be6abe52ac61e1c9dde68fed0608fc0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc9fd150f8532073aaf4cc2d23ba8aed4c55db63c35dbd29e0e7381417d8c2af"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "02dbb1f1788c6566427e0eac613700fda4e21c939a45c4aa4d277b77d59de61b"
    sha256 cellar: :any,                 x86_64_linux:      "77b678d2cf7a90d59d93082c486adcb1ea837dcee04f3f620fa753c6c381e2fc"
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
