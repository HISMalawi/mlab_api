class Api::V1::PrintoutController < ApplicationController
  def print_accession_number
    order = Order.find_by_accession_number(params[:accession_number])
    person = order.encounter.client.person
    label = PrintoutService.print_accession_number(person, order)
    label = PrintoutService.oerr_printout(label, person, order) if params[:oerr].present?
    send_data label, type: 'application/label;charset=utf-8',
                     stream: false,
                     filename: "#{person.id}-#{SecureRandom.hex(12)}.lbl",
                     disposition: 'inline',
                     refresh: "1; url=#{params[:redirect_to]}"
  end

  def print_tracking_number
    order = Order.find_by_tracking_number(params[:tracking_number])
    person = order.encounter.client.person
    label = PrintoutService.print_tracking_number(person, order)
    send_data label, type: 'application/label;charset=utf-8',
                     stream: false,
                     filename: "#{person.id}-#{SecureRandom.hex(12)}.lbl",
                     disposition: 'inline',
                     refresh: "1; url=#{params[:redirect_to]}"
  end

  def print_zebra_report
    is_cross_match = params[:is_cross_match].blank? ? false : true
    order = Order.find(params[:order_id])
    person = order.encounter.client.person
    label  = PrintoutService.print_zebra_report(person, order, params[:tests], is_cross_match)
    # The label was generated for the user to print, so the order's results count as printed
    PrintoutService.track_order_prints([order.id]) if label.present?
    send_data label, type: 'application/label;charset=utf-8',
                     stream: false,
                     filename: "#{person.id}-#{SecureRandom.hex(12)}.lbl",
                     disposition: 'inline',
                     refresh: "1; url=#{params[:redirect_to]}"
  end

  def print_patient_report
    printer_name = params[:printer_name]
    order_ids = params[:order_ids]
    client_id = params[:client_id]
    encounter_id = params[:encounter_id]
    print_format = params[:print_format] || 'a4' # 'a4', 'thermal_80mm', 'thermal_110mm'
    is_cross_match = params[:is_cross_match] || false
    test_ids = normalized_test_ids # Required for thermal printing
    
    # Validate required parameters
    if printer_name.blank?
      render json: { error: 'Printer name is required' }, status: :unprocessable_entity
      return
    end
    
    if order_ids.blank?
      render json: { error: 'Order IDs are required' }, status: :unprocessable_entity
      return
    end
    
    if client_id.blank?
      render json: { error: 'Client ID is required' }, status: :unprocessable_entity
      return
    end
    
    printer = Printer.find_by(name: printer_name)
    
    unless printer
      render json: { error: 'Printer not found' }, status: :unprocessable_entity
      return
    end
    
    # Route to appropriate print function based on printer type
    if printer.thermal?
      handle_thermal_printing(printer, order_ids, test_ids, print_format, is_cross_match)
    else
      handle_a4_printing(printer_name, order_ids, client_id, encounter_id)
    end
  end

  def print_thermal_report
    printer_name = params[:printer_name]
    order_id = params[:order_id]
    test_ids = normalized_test_ids
    print_format = params[:print_format] || 'thermal_80mm'
    is_cross_match = params[:is_cross_match] || false
    is_blood_transfusion = params[:is_blood_transfusion] || false
    
    # Validate required parameters
    if printer_name.blank?
      render json: { error: 'Printer name is required' }, status: :unprocessable_entity
      return
    end
    
    if order_id.blank?
      render json: { error: 'Order ID is required' }, status: :unprocessable_entity
      return
    end
    
    printer = Printer.find_by(name: printer_name)
    
    unless printer
      render json: { error: 'Printer not found' }, status: :unprocessable_entity
      return
    end
    
    unless printer.thermal?
      render json: { error: 'Printer is not a thermal printer' }, status: :unprocessable_entity
      return
    end
    
    unless printer.ip_address.present?
      render json: { error: 'Thermal printer IP address not configured' }, status: :unprocessable_entity
      return
    end
    
    order = Order.find(order_id)
    person = order.encounter.client.person
    
    # Use printer's actual printer_type for format
    actual_format = printer.printer_type.sub('thermal_', '')
    thermal_output = if is_blood_transfusion
                      PrintoutService.print_blood_transfusion_label(order, test_ids, actual_format)
                    else
                      PrintoutService.print_thermal_report(person, order, test_ids, actual_format, is_cross_match)
                    end
    
    # Debug logging for thermal template data
    Rails.logger.debug "=== Thermal Printer Template Data ==="
    Rails.logger.debug "Printer: #{printer.name} (#{printer.printer_type})"
    Rails.logger.debug "Order ID: #{order.id}"
    Rails.logger.debug "Format: #{actual_format}"
    Rails.logger.debug "Test IDs: #{test_ids.inspect}"
    Rails.logger.debug "Template Output Length: #{thermal_output.length} characters"
    Rails.logger.debug "Template Output Preview (first 500 chars):"
    Rails.logger.debug thermal_output[0..500] if thermal_output.length > 500
    Rails.logger.debug thermal_output if thermal_output.length <= 500
    Rails.logger.debug "=== End Thermal Template Data ==="
    
    # Send to thermal printer
    print_result = PrintoutService.send_to_thermal_printer(thermal_output, printer)
    
    if print_result == true
      render json: { printed: true, message: 'Thermal label printed successfully' }
    else
      error_message = print_result.is_a?(Hash) ? print_result[:error] : 'Failed to print thermal label'
      render json: { printed: false, message: error_message }, status: :unprocessable_entity
    end
  end

  def preview_thermal_report
    order_id = params[:order_id]
    test_ids = normalized_test_ids
    print_format = params[:print_format] || 'thermal_80mm'
    is_cross_match = params[:is_cross_match] || false
    is_blood_transfusion = params[:is_blood_transfusion] || false
    
    # Validate required parameters
    if order_id.blank?
      render json: { error: 'Order ID is required' }, status: :unprocessable_entity
      return
    end
    
    order = Order.find(order_id)
    person = order.encounter.client.person
    
    thermal_output = if is_blood_transfusion
                      PrintoutService.print_blood_transfusion_label(order, test_ids, print_format.sub('thermal_', ''))
                    else
                      PrintoutService.print_thermal_report(person, order, test_ids, print_format.sub('thermal_', ''), is_cross_match)
                    end
    
    # Debug logging for thermal template data (for testing without actual printer)
    Rails.logger.debug "=== Thermal Preview Template Data ==="
    Rails.logger.debug "Order ID: #{order_id}"
    Rails.logger.debug "Format: #{print_format}"
    Rails.logger.debug "Test IDs: #{test_ids.inspect}"
    Rails.logger.debug "Template Output Length: #{thermal_output.length} characters"
    Rails.logger.debug "Template Output Preview (first 500 chars):"
    Rails.logger.debug thermal_output[0..500] if thermal_output.length > 500
    Rails.logger.debug thermal_output if thermal_output.length <= 500
    Rails.logger.debug "=== End Thermal Preview Template Data ==="
    
    render plain: thermal_output, content_type: 'text/plain'
  end

  # ESC/POS slip for printers driven by the client device itself (e.g. Android POS terminals)
  def escpos_thermal_report
    order_id = params[:order_id]
    print_format = params[:print_format] || 'thermal_80mm'
    is_cross_match = params[:is_cross_match].present? && params[:is_cross_match].to_s != 'false'

    if order_id.blank?
      render json: { error: 'Order ID is required' }, status: :unprocessable_entity
      return
    end

    order = Order.find(order_id)
    slip = EscposPrintService.generate_report(order, normalized_test_ids, print_format.sub('thermal_', ''),
                                              is_cross_match:)
    render json: { data: Base64.strict_encode64(slip) }
  end

  # Slip content as JSON, rendered by the client as an 80mm page and sent to the
  # device's print service (e.g. the built-in printer of an Android POS terminal)
  #
  # With encounter_id ("Print all tests for this patient") the slip covers every
  # order of that visit, matching the A4 report; otherwise just order_id.
  def thermal_slip
    order_id = params[:order_id]
    encounter_id = params[:encounter_id]
    is_cross_match = params[:is_cross_match].present? && params[:is_cross_match].to_s != 'false'

    if order_id.blank? && encounter_id.blank?
      render json: { error: 'Order ID is required' }, status: :unprocessable_entity
      return
    end

    orders = encounter_id.present? ? Order.where(encounter_id:).order(:id).to_a : [Order.find(order_id)]
    if orders.empty?
      render json: { error: 'No orders found for this encounter' }, status: :not_found
      return
    end

    render json: EscposPrintService.slip_data(orders, normalized_test_ids, is_cross_match:)
  end

  def print_stock_order
    printer_name = params[:printer_name]
    stock_order_id = params[:id]
    
    # Validate required parameters
    if printer_name.blank?
      render json: { error: 'Printer name is required' }, status: :unprocessable_entity
      return
    end
    
    if stock_order_id.blank?
      render json: { error: 'Stock order ID is required' }, status: :unprocessable_entity
      return
    end
    
    grover = Grover.new("http://#{request.host}:#{request.port}/api/v1/print_reports/stock_order/#{stock_order_id}",
                        display_header_footer: true,
                        footer_template: "<div class='text right' style='align: center; margin-left: 50%'>Page <span class='pageNumber'>
                        </span> of <span class='totalPages'></span></div>",
                        margin: { top: '0in', bottom: '0.5in' }, format: 'A4', print_background: true).to_pdf
    directory_name = 'stock_orders'
    printed = PrintoutService.print_general_report(grover, printer_name, directory_name)
    render json: { printed: }
  end

  def print_general_report
    uploaded_file = params[:pdf]
    printer_name = params[:printer_name]
    
    # Validate required parameters
    if uploaded_file.blank?
      render json: { error: 'PDF file is required' }, status: :unprocessable_entity
      return
    end
    
    if printer_name.blank?
      render json: { error: 'Printer name is required' }, status: :unprocessable_entity
      return
    end
    
    directory_name = 'general_reports'
    printed = PrintoutService.print_general_report(uploaded_file, printer_name, directory_name)
    render json: { printed: }
  end

  private

  def normalized_test_ids
    value = params[:test_ids]
    return [] if value.blank?
    
    parsed = value.is_a?(String) ? JSON.parse(value) : value
    Array(parsed)
  rescue JSON::ParserError
    raise ActionController::BadRequest, 'test_ids must be an array or a JSON array'
  end
  def handle_thermal_printing(printer, order_ids, test_ids, print_format, is_cross_match)
    unless printer&.thermal?
      render json: { error: 'Printer is not a thermal printer' }, status: :unprocessable_entity
      return
    end
    
    unless printer.ip_address.present?
      render json: { error: 'Thermal printer IP address not configured' }, status: :unprocessable_entity
      return
    end
    
    order_ids = JSON.parse(order_ids) if order_ids.is_a?(String)
    order = Order.find(Array(order_ids).first)
    person = order.encounter.client.person
    
    # Use printer's actual printer_type for format
    actual_format = printer.printer_type.sub('thermal_', '')
    thermal_output = PrintoutService.print_thermal_report(person, order, test_ids, actual_format, is_cross_match)
    
    # Debug logging for thermal template data
    Rails.logger.debug "=== Thermal Printer Template Data ==="
    Rails.logger.debug "Printer: #{printer.name} (#{printer.printer_type})"
    Rails.logger.debug "Order ID: #{order.id}"
    Rails.logger.debug "Format: #{actual_format}"
    Rails.logger.debug "Test IDs: #{test_ids.inspect}"
    Rails.logger.debug "Template Output Length: #{thermal_output.length} characters"
    Rails.logger.debug "Template Output Preview (first 500 chars):"
    Rails.logger.debug thermal_output[0..500] if thermal_output.length > 500
    Rails.logger.debug thermal_output if thermal_output.length <= 500
    Rails.logger.debug "=== End Thermal Template Data ==="
    
    # Send to thermal printer
    print_result = PrintoutService.send_to_thermal_printer(thermal_output, printer)
    
    if print_result == true
      render json: { printed: true, message: 'Thermal label printed successfully' }
    else
      error_message = print_result.is_a?(Hash) ? print_result[:error] : 'Failed to print thermal label'
      render json: { printed: false, message: error_message }, status: :unprocessable_entity
    end
  end

  def handle_a4_printing(printer_name, order_ids, client_id, encounter_id)
    directory_name = 'patient_reports'
    preview_page_url = "http://#{request.host}:#{request.port}/api/v1/print_reports?from=&to=&client_id=#{client_id}&order_ids=#{JSON.parse(order_ids)}&encounter_id=#{encounter_id}"
    grover = Grover.new(preview_page_url,
                        display_header_footer: true,
                        footer_template: "<div class='text right' style='align: center; margin-left: 50%'>Page <span class='pageNumber'>
                        </span> of <span class='totalPages'></span></div>",
                        margin: { top: '0in', bottom: '0.5in' }, format: 'A4', print_background: true).to_pdf
    order_ids = Order.where(encounter_id:).pluck(:id) if encounter_id.present?
    order_ids = order_ids.is_a?(String) ? JSON.parse(order_ids) : order_ids unless encounter_id.present?
    printed = PrintoutService.print_patient_report(grover, printer_name, directory_name, order_ids)
    render json: { printed: }
  end
end
