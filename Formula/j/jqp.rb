class Jqp < Formula
  desc "TUI playground to experiment and play with jq"
  homepage "https://github.com/noahgorstein/jqp"
  url "https://github.com/noahgorstein/jqp/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "9867603fa20773b6bc701b15cfd1b1ea984c741151825eb83e8d6778fde6d18a"
  license "MIT"

  bottle do
    manifest_sha256 "0a4176a69278b53c5bd358fdca1b6b02b4857613864cdad1c281545249c573a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ea958efb8358d8d70e3a4591dde203061b1755f9e82ab0e19337830fb74aefdb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea958efb8358d8d70e3a4591dde203061b1755f9e82ab0e19337830fb74aefdb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea958efb8358d8d70e3a4591dde203061b1755f9e82ab0e19337830fb74aefdb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "90452d86776348cc64fe46a6abecf7e7cdcc33f3ed40349ee385e410ad867636"
    sha256 cellar: :any,                 x86_64_linux:      "11496cbb1979be14079e6aa6827499e72bf1a85fa3c807fa3a8c090ddab6cc93"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"jqp", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jqp --version")

    require "pty"
    output = ""
    PTY.spawn(bin/"jqp") do |r, _w, pid|
      r.each_line { |line| output += line }
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.wait(pid)
    end
    assert_match "Error: please provide an input file", output
  end
end
