class Luxdmx < Formula
  desc "Control DMX lighting over Art-Net 4 and sACN via CLI or MCP"
  homepage "https://github.com/raydeoliveira/luxdmx"
  version "0.2.2"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.2/luxdmx-0.2.2-macos-arm64.tar.gz"
    sha256 "0f3ad36c32c556585d15df432ec5d81edff5d770b9583522cce01a815f42f8fe"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.2/luxdmx-0.2.2-linux-x86_64.tar.gz"
    sha256 "610966c0b1390592b6a9f2312fc667aef4242d04e201aa7b6f4f2e7babb2ee25"
  end

  def install
    bin.install "luxdmx"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "luxdmx 0.2.2", shell_output("#{bin}/luxdmx --version")
    describe_json = shell_output("#{bin}/luxdmx --describe")
    assert_match "\"schema_version\":1", describe_json
    solve_json = shell_output("#{bin}/luxdmx solve --gel L201 --dim 80 --fixture aputure-600c-rgbww --json")
    assert_match "\"L201\"", solve_json
  end
end
