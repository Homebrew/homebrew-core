class Sbomasm < Formula
  desc "Tool to assemble and edit SBOMs"
  homepage "https://github.com/interlynk-io/sbomasm"
  url "https://github.com/interlynk-io/sbomasm/archive/refs/tags/v2.1.3.tar.gz"
  sha256 "6df917962603e1de33ab83e56f9c22391cd519693bfa8b09040ffd7faa999e78"
  license "Apache-2.0"
  head "https://github.com/interlynk-io/sbomasm.git", branch: "main"

  bottle do
    manifest_sha256 "760cb374a9797276a181698c2498917c1184034a759bea350ef3f64bbda120d7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3aa6458b002f53835019384a25f2ddfb602361b458eb4dae0d633346f7a81cc2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3aa6458b002f53835019384a25f2ddfb602361b458eb4dae0d633346f7a81cc2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3aa6458b002f53835019384a25f2ddfb602361b458eb4dae0d633346f7a81cc2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a5679dd3ba96182d5a31017308c9bcb76d4dcfa1e9076cf83d9c1d3c9ecdf371"
    sha256 cellar: :any,                 x86_64_linux:      "3dbeb6f0c98603813067c75685ef17290eb8f5f55443da51606bfc468f887080"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    commit = build.head? ? Utils.git_head : tap.user
    ldflags = %W[
      -X sigs.k8s.io/release-utils/version.gitVersion=#{version}
      -X sigs.k8s.io/release-utils/version.gitCommit=#{commit}
      -X sigs.k8s.io/release-utils/version.gitTreeState=clean
      -X sigs.k8s.io/release-utils/version.buildDate=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable bin/"sbomasm", shell_parameter_format: :cobra
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sbomasm version")

    %w[foo bar].each do |name|
      (testpath/"#{name}.cdx.json").write <<~JSON
        {
          "bomFormat": "CycloneDX",
          "specVersion": "1.6",
          "version": 1,
          "metadata": {
            "component": { "type": "application", "name": "#{name}", "version": "1.0.0" }
          },
          "components": [
            { "type": "library", "name": "lib#{name}", "version": "2.0.0" }
          ]
        }
      JSON
    end

    system bin/"sbomasm", "assemble", "--name=app", "--version=1.0.0", "--type=application",
                          "--output=app.cdx.json", "foo.cdx.json", "bar.cdx.json"
    components = JSON.parse((testpath/"app.cdx.json").read)["components"]
    assert_equal %w[foo bar], components.map { |component| component["name"] }

    output = shell_output "#{bin}/sbomasm edit --subject=document --author='Homebrew (test@brew.sh)' app.cdx.json"
    assert_match '"email": "test@brew.sh"', output
  end
end
