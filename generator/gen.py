import json
import pathlib
import argparse


def gen_module(mod: str, outdir: str) -> None:
    verilog: str = f"""
    module {mod};

    endmodule;
    """
    out_file: pathlib.Path = pathlib.Path(outdir) / f"{mod}.v"
    with open(out_file, "w") as f:
        f.write(verilog)

def get_soc(soc: dict, outdir: str) -> None:

    top_verilog: str = "module top;\n"
    top_cmake: str = "ip_sources(${IP_LIB} SYSTEMVERILOG\n" #)

    for mod_name, mod_inst in soc.items():
        gen_module(mod_name, outdir)

        top_verilog += f"    {mod_name} {mod_inst}();\n"
        top_cmake   += f"    ${{ARG_OUTDIR}}/{mod_name}.v\n"
        

    top_verilog += "endmodule;"
    top_cmake += ")\n"

    top_vfile: pathlib.Path = pathlib.Path(outdir) / "top.v"
    with open(top_vfile, "w") as f:
        f.write(top_verilog)

    top_cmake_file: pathlib.Path = pathlib.Path(outdir) / "files.cmake"
    with open(top_cmake_file, "w") as f:
        f.write(top_cmake)


def main():
    parser = argparse.ArgumentParser(
        description="Split a text file into multiple files, one per line."
    )
    parser.add_argument("input_file", help="Path to the input file")
    parser.add_argument("output_dir", help="Directory to save output files")

    args = parser.parse_args()

    with open(args.input_file, "r") as f:
        data = json.load(f)

        get_soc(data, args.output_dir)


if __name__ == "__main__":
    main()

