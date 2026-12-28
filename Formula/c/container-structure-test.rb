class ContainerStructureTest < Formula
  desc "Validate the structure of your container images"
  homepage "https://github.com/GoogleContainerTools/container-structure-test"
  url "https://github.com/GoogleContainerTools/container-structure-test/archive/refs/tags/v1.22.1.tar.gz"
  sha256 "186bb1493ebb3c597e53b2a7abd5460c683c63d404e44a64223d26bb3315841d"
  license "Apache-2.0"
  head "https://github.com/GoogleContainerTools/container-structure-test.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "cf09558e41273f78e1b59030bfdec656e23651761032dea0f3a5ca3cd9c63ec4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1d11212eb7fec9eff92e7c7da36079185920fca256e4d1a7c85e10de94ebe8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1d11212eb7fec9eff92e7c7da36079185920fca256e4d1a7c85e10de94ebe8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1d11212eb7fec9eff92e7c7da36079185920fca256e4d1a7c85e10de94ebe8b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6db35f8a25f2f17c325c3b9d7b9d23187a0ecaf1e266781a69cc9046f2e0d387"
    sha256 cellar: :any,                 x86_64_linux:      "6efc23a6891d0519454037033430f0ddbf096b6e884336c2af4340021d52fef5"
  end

  depends_on "go" => :build

  # Small Docker image to run tests against
  resource "homebrew-test_resource", :test do
    url "https://gist.githubusercontent.com/AndiDog/1fab301b2dbc812b1544cd45db939e94/raw/5160ab30de17833fdfe183fc38e4e5f69f7bbae0/busybox-1.31.1.tar", using: :nounzip
    sha256 "ab5088c314316f39ff1d1a452b486141db40813351731ec8d5300db3eb35a316"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    project = "github.com/GoogleContainerTools/container-structure-test"
    ldflags = %W[
      -X #{project}/pkg/version.version=#{version}
      -X #{project}/pkg/version.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/container-structure-test"
    generate_completions_from_executable(bin/"container-structure-test", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.yml").write <<~YAML
      schemaVersion: "2.0.0"

      fileContentTests:
        - name: root user
          path: "/etc/passwd"
          expectedContents:
            - "root:x:0:0:root:/root:/bin/sh\\n.*"

      fileExistenceTests:
        - name: Basic executable
          path: /bin/test
          shouldExist: yes
          permissions: '-rwxr-xr-x'
    YAML

    args = %w[
      --driver tar
      --json
      --image busybox-1.31.1.tar
      --config test.yml
    ].join(" ")

    resource("homebrew-test_resource").stage testpath
    json_text = shell_output("#{bin}/container-structure-test test #{args}")
    res = JSON.parse(json_text)
    assert_equal res["Pass"], 2
    assert_equal res["Fail"], 0
  end
end
