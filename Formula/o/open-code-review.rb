class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.7.tar.gz"
  sha256 "bbd4224d9cde059e8792ab9f99961b8e1eff51b318f2351b01575ae5d8f2bb17"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "b3cbd87d40c4406068c80710f8c74f35df56aaf35638dafa2071061b56683c2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75d0de324c3bdc9c0d6f889d0bc653d76801fc80a46e23ceb85dbedbf0990419"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "75d0de324c3bdc9c0d6f889d0bc653d76801fc80a46e23ceb85dbedbf0990419"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "75d0de324c3bdc9c0d6f889d0bc653d76801fc80a46e23ceb85dbedbf0990419"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eb3d505c8903a7c74bbbe267ab6ded62764bee578cd942ffe19c3bec7af55468"
    sha256 cellar: :any,                 x86_64_linux:      "699048819f9fb504bd17a76dd0d3ab7cd9a993d2d14b632748fe185f057bb4f5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"ocr"), "./cmd/opencodereview"
    generate_completions_from_executable(bin/"ocr", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ocr --version")

    # "rules check" resolves which built-in review rule applies to a file.
    # It runs fully offline but expects to sit inside a git repo.
    system "git", "init", testpath
    (testpath/"main.go").write "package main\n"
    output = shell_output("#{bin}/ocr rules check main.go")
    assert_match "File: main.go", output
    assert_match "Pattern: **/*.go", output
    assert_match "Source: System built-in", output
  end
end
