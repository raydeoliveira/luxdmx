class Luxdmx < Formula
  desc "Control DMX lighting over Art-Net 4 and sACN via CLI or MCP"
  homepage "https://github.com/raydeoliveira/luxdmx"
  version "0.2.1"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.1/luxdmx-0.2.1-macos-arm64.tar.gz"
    sha256 "e5181c759b01da70891d337ff7b103fc48edddcaa5e7e7ea2388fe0df162d83f"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.1/luxdmx-0.2.1-linux-x86_64.tar.gz"
    sha256 "6ca7c7164051e5b6ebb3b3387d9c8e751baa0af7df0a55dbac5d609d8a37d59e"
  end

  def install
    bin.install "luxdmx"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "luxdmx 0.2.1", shell_output("#{bin}/luxdmx --version")
    describe_json = shell_output("#{bin}/luxdmx --describe")
    assert_match "\"schema_version\":1", describe_json
    solve_json = shell_output("#{bin}/luxdmx solve --gel L201 --dim 80 --fixture aputure-600c-rgbww --json")
    assert_match "\"L201\"", solve_json
  end
end
