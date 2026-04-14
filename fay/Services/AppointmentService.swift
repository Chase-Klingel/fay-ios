//
//  AppointmentService.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

protocol AppointmentService: Sendable {
    func fetchAppointments(token: String) async throws -> [Appointment]
}
