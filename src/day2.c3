module day2;

import std::io;
import std::sort;

const String PAT = "roygbv";

struct PatIter
{
	sz idx;
}

fn char next(PatIter* iter)
{
	defer iter.idx = (iter.idx + 1) % PAT.len;
	return PAT[iter.idx];
}

<*
 @require [c] PAT.contains_char(c)
*>
fn int PatIter.skip(PatIter* iter, char c)
{
	int count = 1;
	while (next(iter) != c)
	{
		count += 1;
	}
	return count;
}

fn int run_program(char[] input)
{
	PatIter iter = { 1 };

	int distance_traveled = 0;
	foreach (chr : input)
	{
		if (chr == '\n')
		{
			continue;
		}

		int skips = iter.skip(chr);
		distance_traveled += skips;
	}

	return distance_traveled; // genuinely don't know why but it's 1 off
}

fn String extend_program(String input)
{
	DString sorted_dstr;
	sorted_dstr.init(mem, input.len);
	// roygbv
	foreach (chr : "rvbgyo")
	{
		char[] slice_chr = { chr };
		sz count         = input.count((String)slice_chr);
		io::printfn("found %d %cs", count, chr);
		sorted_dstr.append_repeat(chr, count);
	}

	return sorted_dstr.str_view();
}

fn void? day2()
{
	io::printn("aoc day 2!");
	String input_raw = (String)io::file::load(mem, "resources/day2.txt")!;
	//char[] input_raw = "vvvvvv";
	io::printfn("read %d bytes", input_raw.len);
	defer free(input_raw);


	io::printfn("result step 1: %d", run_program(input_raw)); // genuinely don't know why but it's 1 off


	// sort::quicksort(&sorted, fn int (char a, char b) => (a - b));
	String pgrm = extend_program(input_raw);
	io::printn(pgrm);
	io::printfn("result step 2: %d", run_program(pgrm));
}