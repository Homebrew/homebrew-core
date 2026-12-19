class Colibri < Formula
  include Language::Python::Shebang

  desc "Run huge mixture-of-experts LLMs by streaming experts from disk"
  homepage "https://justvugg.github.io/colibri"
  url "https://github.com/JustVugg/colibri/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "5e0d054e2d96f65279ad904a0fb8e70b2c53e31f86041f165aeb8a9f26475e2a"
  license "Apache-2.0"
  head "https://github.com/JustVugg/colibri.git", branch: "main"

  depends_on "python@3.15"

  on_macos do
    depends_on "libomp"
  end

  def install
    args = %W[PREFIX=#{prefix} PYTHON=#{which("python3.15")}]
    if OS.mac?
      # The Metal shader is compiled at runtime, so no offline Metal compiler is needed.
      args += %W[OMPDIR=#{formula_opt_prefix("libomp")} METAL=1]
    else
      # The Makefile defaults to -march=native on Linux.
      arch = Hardware::CPU.arm? ? "armv8-a" : Hardware.oldest_cpu
      args << "ARCH=#{arch}"
    end

    system "make", "-C", "c", "install", *args
    rewrite_shebang detected_python_shebang, bin/"coli"
  end

  test do
    (testpath/"model/config.json").write <<~JSON
      { "architectures": ["OlmoeForCausalLM"], "model_type": "olmoe" }
    JSON

    output = shell_output("#{bin}/coli doctor --model #{testpath}/model 2>&1", 1)
    assert_match "OLMoE family is registered", output
    assert_match "engine executable is ready", output
    assert_match "no safetensors shards", output

    assert_match "this is the OLMoE engine", shell_output("#{libexec}/colibri/olmoe 2>&1", 1)
  end
end
