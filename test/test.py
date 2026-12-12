import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


MAIN_GREEN_T = 20
BRANCH_GREEN_T = 12
YELLOW_T = 4
ALL_RED_T = 2


async def tick(dut, cycles=1):
    await ClockCycles(dut.clk, cycles)
    await Timer(1, unit="ns")


def check_lights(dut, value):
    assert int(dut.uo_out.value) & 0x3F == value
    assert int(dut.uio_out.value) == 0
    assert int(dut.uio_oe.value) == 0


@cocotb.test()
async def test_traffic_signal_sequence(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await tick(dut, 2)
    dut.rst_n.value = 1
    await tick(dut)
    check_lights(dut, 0b100001)

    # With no waiting traffic, each main-road green interval restarts.
    await tick(dut, MAIN_GREEN_T * 2)
    check_lights(dut, 0b100001)

    # A waiting vehicle is sampled at the end of the current green interval.
    await tick(dut, MAIN_GREEN_T - 2)
    dut.ui_in.value = 1
    await tick(dut)
    check_lights(dut, 0b100010)

    await tick(dut, YELLOW_T)
    check_lights(dut, 0b100100)
    await tick(dut, ALL_RED_T)
    check_lights(dut, 0b001100)

    # The branch cycle completes irrespective of the detector input.
    dut.ui_in.value = 0
    await tick(dut, BRANCH_GREEN_T)
    check_lights(dut, 0b010100)
    await tick(dut, YELLOW_T)
    check_lights(dut, 0b100100)
    await tick(dut, ALL_RED_T)
    check_lights(dut, 0b100001)
