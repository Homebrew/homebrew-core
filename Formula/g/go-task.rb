class GoTask < Formula
  desc "Task is a task runner/build tool that aims to be simpler and easier to use"
  homepage "https://taskfile.dev/"
  url "https://github.com/go-task/task/archive/refs/tags/v3.55.0.tar.gz"
  sha256 "46dd88f70bfb2bb5592a535c3dc59a8f05c7422ef26ccc17b59bef758b16633b"
  license "MIT"
  head "https://github.com/go-task/task.git", branch: "main"

  bottle do
    manifest_sha256 "30ee26047c56b141ba668e2245ae61a79c8cdeea7a431a2b40b9c9aa33d90f10"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "483e491e5874a0ae5bcfa08527c2c276880be093848aa4cab684774163815ad5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "483e491e5874a0ae5bcfa08527c2c276880be093848aa4cab684774163815ad5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "483e491e5874a0ae5bcfa08527c2c276880be093848aa4cab684774163815ad5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "65c7ebe2f037692a0162273cd144ae575a54a20e82daa766f58304f2677ce9ac"
    sha256 cellar: :any,                 x86_64_linux:      "22a638ba28432fb02b127c7736ed10dfc454e523696a4e6eb6d84d5acb93dc4c"
  end

  depends_on "go" => :build

  conflicts_with "task", because: "both install `task` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/go-task/task/v3/internal/version.version=#{version}
      -X github.com/go-task/task/v3/internal/version.sum=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"task"), "./cmd/task"
    bash_completion.install "completion/bash/task.bash" => "task"
    zsh_completion.install "completion/zsh/_task"
    fish_completion.install "completion/fish/task.fish"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/task --version")

    (testpath/"Taskfile.yml").write <<~YAML
      version: '3'

      tasks:
        test:
          cmds:
            - echo 'Testing Taskfile'
    YAML

    output = shell_output("#{bin}/task --silent test")
    assert_match "Testing Taskfile", output
  end
end
