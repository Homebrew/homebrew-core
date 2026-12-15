class Poutine < Formula
  desc "Security scanner that detects vulnerabilities in build pipelines"
  homepage "https://boostsecurityio.github.io/poutine/"
  url "https://github.com/boostsecurityio/poutine/archive/refs/tags/v1.1.7.tar.gz"
  sha256 "6dbdac41694f43c6ab8663a6bd517e6d640b8714d3286b8bba2c87ca2a8c6422"
  license "Apache-2.0"
  head "https://github.com/boostsecurityio/poutine.git", branch: "main"

  bottle do
    manifest_sha256 "d9360c063db1e05523c326ae0a2f809053e999664b3930ec85054a0c288cdbe4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a5a769c6888ae3d4ed0c67cc894db65bad9f22e7e509539740f5f0e51fb0d161"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a5a769c6888ae3d4ed0c67cc894db65bad9f22e7e509539740f5f0e51fb0d161"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a5a769c6888ae3d4ed0c67cc894db65bad9f22e7e509539740f5f0e51fb0d161"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b5bb3ce716180a8c3e26de1733fed26e90114f6067bc29d3e126d2ca7b107320"
    sha256 cellar: :any,                 x86_64_linux:      "8c7be618bff2b15c608bacdea510e30ff3e25ea6cbd5fd9b29ad823b3dda5a63"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)

    generate_completions_from_executable(bin/"poutine", shell_parameter_format: :cobra)
  end

  test do
    mkdir testpath/".poutine"
    (testpath/".poutine.yml").write <<~YAML
      include:
      - path: .poutine
      ignoreForks: true
    YAML

    assert_match version.to_s, shell_output("#{bin}/poutine version")

    # Creating local Git repo with vulnerable test file that the scanner can detect
    # This makes no outbound network call and does not read or write outside the of the temp directory
    (testpath/"repo/.github/workflows/").mkpath
    system "git", "-C", testpath/"repo", "init"
    system "git", "-C", testpath/"repo", "remote", "add", "origin", "git@github.com:actions/whatever.git"
    (testpath/"repo/.github/workflows/build.yml").write <<~YAML
      on:
        pull_request_target:
      jobs:
        test:
          runs-on: ubuntu-latest
          steps:
          - uses: actions/checkout@v3
            with:
              ref: ${{ github.event.pull_request.head.sha }}
              allow-unsafe-pr-checkout: true
          - run: make test
    YAML
    system "git", "-C", testpath/"repo", "add", ".github/workflows/build.yml"
    system "git", "-C", testpath/"repo", "commit", "-m", "message"
    assert_match "Detected usage of `make`", shell_output("#{bin}/poutine analyze_local #{testpath}/repo")
  end
end
